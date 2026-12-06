#!/usr/bin/env bash
# Brings up the acceptance suite's own stack, running the code checked out under components/, and
# takes it down again. `up` starts from scratch; `down` deletes everything the stack keeps.
source "$(dirname "$0")/../../scripts/lib.sh"
source "$(dirname "$0")/../../scripts/images.sh"

# One fixed stack beside the developer's. Its name gives its Docker Compose project, network and
# target. Every `matara docker` call names it and its folder, whatever MATARA_STACK_* says.
NAME=acceptance
STACK=$HOME/.matara/$NAME
PORT=28080
PROXY_PORT=28317
CLI=$ROOT/components/matara-cli
MATARA=$CLI/target/release/matara

require_tools() {
  local tool
  for tool; do
    command -v "$tool" >/dev/null || die "$tool is not on PATH"
  done
}

build_cli() {
  require_tools cargo
  require_cloned matara-cli
  echo "==> building matara $(revision matara-cli)"
  # Cargo does not notice that a downloaded command replaced its output, so it must link it again.
  rm -f "$MATARA"
  # From inside the component, so that the Rust toolchain it pins is the one used.
  (cd "$CLI" && cargo build --quiet --release --locked --target-dir "$CLI/target")
}

# Sets IMAGE to the image to run a component's checkout from: the published one when there is one,
# otherwise a local build, which GitHub Actions does not allow.
provide_image() {
  local name=$1 rev reason
  rev=$(revision "$name")
  case $rev in
    *-dirty) reason="the checkout has changes" ;;
    *)
      IMAGE=ghcr.io/arig-si/$name:$rev
      if reason=$(docker pull --quiet "$IMAGE" 2>&1 >/dev/null); then
        echo "==> $name: pulled $IMAGE"
        return
      fi
      reason="could not pull $IMAGE: $reason"
      ;;
  esac
  [ "${GITHUB_ACTIONS-}" != true ] || die "$name at commit ${rev%-dirty}: $reason"
  echo "==> $name: not pulled, $reason"
  build_images "$name"
  IMAGE=$(image "$name")
  echo "==> $name: built $IMAGE"
}

# The target the published command of this machine is built for, empty when there is none.
cli_target() {
  case $(uname -s)-$(uname -m) in
    Darwin-arm64) echo aarch64-apple-darwin ;;
    Linux-aarch64 | Linux-arm64) echo aarch64-unknown-linux-musl ;;
    Linux-x86_64) echo x86_64-unknown-linux-musl ;;
  esac
}

# Downloads the command that matara-cli published for the checked-out commit, and puts it at
# $MATARA. Fails, saying why, when there is none.
download_cli() {
  local sha=$1 target dir tarball
  target=$(cli_target)
  [ -n "$target" ] || { echo "no published command for $(uname -s) $(uname -m)"; return 1; }
  command -v oras >/dev/null || { echo "oras is not on PATH, run mise install"; return 1; }
  dir=$(mktemp -d)
  if ! oras pull --no-tty --output "$dir" "ghcr.io/arig-si/matara-cli:$sha" >"$dir/oras.log" 2>&1; then
    echo "could not pull ghcr.io/arig-si/matara-cli:$sha: $(tail -n 1 "$dir/oras.log")"
    rm -rf "$dir"
    return 1
  fi
  tarball=$(ls "$dir"/matara-*-"$target".tar.gz 2>/dev/null | head -n 1)
  if [ -z "$tarball" ]; then
    echo "ghcr.io/arig-si/matara-cli:$sha has no command for $target"
    rm -rf "$dir"
    return 1
  fi
  tar -xzf "$tarball" -C "$dir"
  mkdir -p "$(dirname "$MATARA")"
  # Always replaced, so that the command is the one of the commit checked out now.
  rm -f "$MATARA"
  mv "$dir/$(basename "$tarball" .tar.gz)/matara" "$MATARA"
  rm -rf "$dir"
}

# Puts the matara command of the matara-cli checkout at $MATARA: the published one when there is
# one, otherwise a local build, which GitHub Actions does not allow.
provide_cli() {
  local rev reason
  rev=$(revision matara-cli)
  case $rev in
    *-dirty) reason="the checkout has changes" ;;
    *)
      if reason=$(download_cli "$rev"); then
        echo "==> matara-cli: downloaded the command of $rev"
        return
      fi
      ;;
  esac
  [ "${GITHUB_ACTIONS-}" != true ] || die "matara-cli at commit ${rev%-dirty}: $reason"
  echo "==> matara-cli: not downloaded, $reason"
  build_cli
  echo "==> matara-cli: built the command of $rev"
}

up() {
  [ ! -e "$STACK" ] || die "the $NAME stack already exists in $STACK: take it down with task acceptance:down"
  require_tools docker git
  require_cloned matara-cli matara matara-docker matarunner

  # The quick one first, so that a run that may not build fails at once.
  provide_cli
  provide_image matara
  local matara_image=$IMAGE
  provide_image matara-docker
  local docker_image=$IMAGE
  provide_image matarunner
  local runner_image=$IMAGE

  echo "==> starting the $NAME stack"
  "$MATARA" docker up --name "$NAME" --dir "$STACK" \
    --port "$PORT" --proxy-port "$PROXY_PORT" \
    --matara-image "$matara_image" \
    --docker-image "$docker_image" \
    --runner-image "$runner_image"
  echo "command: $MATARA --target $NAME"
}

down() {
  if [ ! -e "$STACK" ]; then
    echo "no $NAME stack: $STACK does not exist"
    return
  fi
  # Without a compose file the CLI never started anything here, or has already removed it.
  if [ -f "$STACK/compose.yaml" ]; then
    require_tools docker git
    # The command that is already built, so that a checkout that no longer builds can still be taken down.
    [ -x "$MATARA" ] || provide_cli
    echo "==> stopping the $NAME stack and deleting its data"
    "$MATARA" docker down --name "$NAME" --dir "$STACK" --remove-data --yes
  fi
  # The CLI keeps a folder that holds files it did not put there.
  rm -rf "$STACK"
}

case ${1-} in
  build_cli) build_cli ;;
  up) up ;;
  down) down ;;
  *) die "usage: $0 build_cli|up|down" ;;
esac
