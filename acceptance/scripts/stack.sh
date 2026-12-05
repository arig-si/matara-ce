#!/usr/bin/env bash
# Brings up the acceptance suite's own stack, built from the code checked out under components/, and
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
  # From inside the component, so that the Rust toolchain it pins is the one used.
  (cd "$CLI" && cargo build --quiet --release --locked --target-dir "$CLI/target")
}

up() {
  [ ! -e "$STACK" ] || die "the $NAME stack already exists in $STACK: take it down with task acceptance:down"
  require_tools docker git cargo
  local components="matara matara-docker matarunner"
  require_cloned matara-cli $components

  build_cli
  build_images $components

  echo "==> starting the $NAME stack"
  "$MATARA" docker up --name "$NAME" --dir "$STACK" \
    --port "$PORT" --proxy-port "$PROXY_PORT" \
    --matara-image "$(image matara)" \
    --docker-image "$(image matara-docker)" \
    --runner-image "$(image matarunner)"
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
    [ -x "$MATARA" ] || build_cli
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
