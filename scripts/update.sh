#!/usr/bin/env bash
# Updates the local stack of `matara docker up` to the code checked out under components/:
# builds the images from the checkouts, backs up the database, restarts the stack on those images,
# replaces runners that still carry an older payload and confirms what each container runs.
source "$(dirname "$0")/lib.sh"

STACK=${MATARA_STACK_DIR:-$HOME/.matara/docker}
RUNNER_WAIT_SECONDS=60

for tool in docker git matara; do
  command -v "$tool" >/dev/null || die "$tool is not on PATH"
done
[ -f "$STACK/docker.env" ] || die "no local stack in $STACK: start one with matara docker up"
setting() { sed -n "s/^$1=//p" "$STACK/docker.env"; }
PROJECT=$(setting PROJECT)
INSTANCE=$(setting INSTANCE)

# The commit checked out in a component, marked when the working tree differs from it.
revision() {
  local dir=$ROOT/components/$1 sha
  sha=$(git -C "$dir" rev-parse HEAD)
  [ -z "$(git -C "$dir" status --porcelain)" ] || sha=$sha-dirty
  echo "$sha"
}

image() {
  local rev
  rev=$(revision "$1")
  case $rev in
    *-dirty) echo "matara-local/$1:${rev:0:12}-dirty" ;;
    *) echo "matara-local/$1:${rev:0:12}" ;;
  esac
}

components="matara matara-docker matarunner matara-ext-github"
for name in $components; do
  [ -e "$ROOT/components/$name/.git" ] || die "$name is not cloned, run task components"
done

matara_image=$(image matara)
docker_image=$(image matara-docker)
runner_image=$(image matarunner)
github_image=$(image matara-ext-github)

for name in $components; do
  tag=$(image "$name")
  echo "==> building $tag"
  # Without provenance, an unchanged checkout builds the same image ID, so nothing is restarted for it.
  docker build --quiet --provenance=false \
    --label "org.opencontainers.image.revision=$(revision "$name")" \
    --tag "$tag" "$ROOT/components/$name"
done

# The container of a stack service, running or not.
service_container() {
  docker ps --all --quiet \
    --filter "label=com.docker.compose.project=$PROJECT" \
    --filter "label=com.docker.compose.service=$1"
}

postgres=$(service_container postgres)
if [ -n "$postgres" ] && [ "$(docker inspect --format '{{.State.Running}}' "$postgres")" = true ]; then
  backup=$STACK/backups/matara-$(date +%Y%m%d-%H%M%S).dump
  echo "==> backing up the database to $backup"
  (
    umask 077
    mkdir -p "$STACK/backups"
    docker exec "$postgres" pg_dump --username matara --format custom matara >"$backup"
  )
else
  echo "==> postgres is not running: no database backup"
fi

echo "==> restarting the stack"
matara docker up --dir "$STACK" \
  --matara-image "$matara_image" \
  --docker-image "$docker_image" \
  --runner-image "$runner_image" \
  --extension-image "github=$github_image"

image_id() { docker image inspect --format '{{.Id}}' "$1"; }

runners() {
  docker ps --all --format '{{.Names}}' \
    --filter "label=matara.instance=$INSTANCE" \
    --filter "label=matara.role=runner"
}

# A runner's payload volume is named after the matarunner image it was copied from.
runner_is_current() {
  local volume id
  id=$(image_id "$runner_image")
  id=${id#sha256:}
  volume=$(docker inspect --format '{{range .Mounts}}{{if eq .Destination "/opt/matara"}}{{.Name}}{{end}}{{end}}' "$1" 2>/dev/null) || return 1
  [[ $volume == *"-v1-${id:0:32}"* ]] &&
    [ "$(docker inspect --format '{{.State.Running}}' "$1" 2>/dev/null)" = true ]
}

# matara-docker leaves running runners on the payload they started with. Stopping one makes it remove
# the container and keep its work and home volumes. A Work Item that needs a runner gets a new one on
# the new payload; one that is waiting, say for a review, gets it when there is work again.
replaced=()
for runner in $(runners); do
  runner_is_current "$runner" && continue
  echo "==> replacing runner $runner"
  docker stop "$runner" >/dev/null 2>&1 || true
  replaced+=("$runner")
done

deadline=$((SECONDS + RUNNER_WAIT_SECONDS))
for runner in ${replaced[@]+"${replaced[@]}"}; do
  until runner_is_current "$runner" || [ "$SECONDS" -ge "$deadline" ]; do sleep 3; done
done

echo "==> confirming"
failed=0
confirm_service() {
  local service=$1 component=$2 tag=$3 container
  container=$(service_container "$service")
  if [ -z "$container" ]; then
    if [ "$service" = extension-github ]; then
      echo "$service: not enabled"
    else
      echo "$service: no container" >&2
      failed=1
    fi
  elif [ "$(docker inspect --format '{{.State.Running}} {{.Image}}' "$container")" != "true $(image_id "$tag")" ]; then
    echo "$service: not running $tag" >&2
    failed=1
  else
    echo "$service: running $component $(revision "$component")"
  fi
}
confirm_service matara matara "$matara_image"
confirm_service matara-docker matara-docker "$docker_image"
confirm_service extension-github matara-ext-github "$github_image"

configured=$(docker inspect --format '{{range .Config.Env}}{{println .}}{{end}}' "$(service_container matara-docker)" |
  sed -n 's/^MATARA_DOCKER_RUNNER_IMAGE=//p')
if [ "$configured" = "$runner_image" ]; then
  echo "new runners: matarunner $(revision matarunner)"
else
  echo "new runners: matara-docker uses $configured, not $runner_image" >&2
  failed=1
fi

for runner in $(runners); do
  if runner_is_current "$runner"; then
    echo "$runner: running matarunner $(revision matarunner)"
  else
    echo "$runner: not running matarunner $(revision matarunner)" >&2
    failed=1
  fi
done
for runner in ${replaced[@]+"${replaced[@]}"}; do
  runners | grep -qxF "$runner" ||
    echo "$runner: stopped; Matara starts it on the new matarunner when its Work Item next needs it"
done
exit "$failed"
