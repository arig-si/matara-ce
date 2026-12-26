#!/usr/bin/env bash
# Stops this checkout's stack and removes its containers and network, the Workbenches included.
# Volumes are kept unless --remove-data is given; ~/.matara/<env> is always kept.
source "$(dirname "$0")/lib.sh"

args=(--profile '*' down --remove-orphans)
case ${1:-} in
  '') ;;
  --remove-data) args+=(--volumes) ;;
  *) die "usage: task down [-- --remove-data]" ;;
esac
load_settings

# The provider starts Workbench containers outside the compose project; with it stopped, none comes back.
# They go first: the network they are on cannot be removed while they are.
compose stop ducktory-workbench-docker
if [ -s "$STACK_DIR/config/provider-id" ]; then
  workbenches=$(docker ps --all --quiet \
    --filter "label=si.arig.ducktory.workbench-provider=$(cat "$STACK_DIR/config/provider-id")")
  [ -z "$workbenches" ] || docker rm --force --volumes $workbenches >/dev/null
fi
compose "${args[@]}"
if command -v portless >/dev/null; then portless alias --remove "${MATARA_HOST%.localhost}" >/dev/null 2>&1 || true; fi
