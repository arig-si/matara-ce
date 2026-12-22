#!/usr/bin/env bash
# Signs a Harness in for this checkout's stack. Each Harness has its script in scripts/login/.
source "$(dirname "$0")/lib.sh"

script=$ROOT/scripts/login/${1:-}.sh
[ -n "${1:-}" ] && [ -f "$script" ] ||
  die "usage: task login -- <$(cd "$ROOT/scripts/login" && ls ./*.sh | sed 's|^\./||; s|\.sh$||' | paste -sd'|' -)>"
load_settings
prepare_folders
source "$script"
