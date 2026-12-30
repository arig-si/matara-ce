#!/usr/bin/env bash
source "$(dirname "$0")/../../scripts/stack/lib.sh"
source "$ROOT/scripts/images.sh"

export STACK_SETTINGS=$ROOT/acceptance/stack.env
export STACK_OVERRIDES=$ROOT/acceptance/stack-overrides.sh
export STACK_COMPOSE_FILE=$ROOT/acceptance/compose.yaml
ENV_FILE=$STACK_SETTINGS
CLI=$ROOT/components/matara-cli
MATARA=$ROOT/.local/bin/matara

require_tools() {
  local tool
  for tool; do
    command -v "$tool" >/dev/null || die "$tool is not on PATH"
  done
}

install_cli() {
  mkdir -p "$(dirname "$MATARA")"
  cp "$1" "$MATARA"
}

build_cli() {
  require_tools cargo
  require_cloned matara-cli
  echo "==> building matara $(revision matara-cli)"
  (cd "$CLI" && cargo build --quiet --release --locked --target-dir "$CLI/target")
  install_cli "$CLI/target/release/matara"
}

cli_target() {
  case $(uname -s)-$(uname -m) in
    Darwin-arm64) echo aarch64-apple-darwin ;;
    Linux-aarch64 | Linux-arm64) echo aarch64-unknown-linux-musl ;;
    Linux-x86_64) echo x86_64-unknown-linux-musl ;;
  esac
}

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
  install_cli "$dir/$(basename "$tarball" .tar.gz)/matara"
  rm -rf "$dir"
}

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

pull_image() {
  local ref=$1 output
  if ! output=$(docker pull --quiet "$ref" 2>&1); then
    echo "could not pull $ref: $(tail -n 1 <<<"$output")"
    return 1
  fi
}

services_of() {
  compose config --format json |
    jq -r --arg context "$ROOT/components/$1" '.services | to_entries[] | select(.value.build.context == $context).key'
}

provide_image() {
  local name=$1 rev ref reason service
  local -a services
  services=($(services_of "$name"))
  [ ${#services[@]} -gt 0 ] || die "no service of the stack is built from components/$name"
  rev=$(revision "$name")
  ref=ghcr.io/arig-si/$name:$rev
  case $rev in
    *-dirty) reason="the checkout has changes" ;;
    *)
      if [ "$name" = matara ] && [[ $(revision ducktory-design-system) == *-dirty ]]; then
        reason="the checkout of ducktory-design-system has changes"
      elif reason=$(pull_image "$ref"); then
        for service in "${services[@]}"; do docker tag "$ref" "$COMPOSE_PROJECT_NAME-$service"; done
        echo "==> $name: pulled the image of $rev"
        return
      fi
      ;;
  esac
  [ "${GITHUB_ACTIONS-}" != true ] || die "$name at commit ${rev%-dirty}: $reason"
  echo "==> $name: not pulled, $reason"
  compose build "${services[@]}"
  echo "==> $name: built the image of $rev"
}

up() {
  load_settings
  [ ! -e "$STACK_DIR" ] || die "the $NAME stack already exists in $STACK_DIR: take it down with task acceptance:down"
  require_tools docker git jq
  require_cloned matara-cli matara ducktory-design-system ducktory-workbench-docker ducktory-community-extensions

  provide_cli

  local name
  for name in matara ducktory-workbench-docker ducktory-community-extensions; do
    provide_image "$name"
  done
  # up.sh builds only missing images, and the images of an earlier stack stay.
  compose build stand-in-extension
  "$ROOT/scripts/stack/up.sh"
}

down() {
  load_settings
  if [ ! -e "$STACK_DIR" ]; then
    echo "no $NAME stack: $STACK_DIR does not exist"
    return
  fi
  require_tools docker
  echo "==> stopping the $NAME stack and deleting its data"
  "$ROOT/scripts/stack/down.sh" --remove-data
  rm -rf "$STACK_DIR"
}

case ${1-} in
  build_cli) build_cli ;;
  up) up ;;
  down) down ;;
  *) die "usage: $0 build_cli|up|down" ;;
esac
