#!/usr/bin/env bash
# Creates .env.local with this checkout's stack settings, when it is missing.
source "$(dirname "$0")/lib.sh"

[ ! -f "$ENV_FILE" ] || exit 0

name=$(basename "$ROOT" | tr '[:upper:]' '[:lower:]' | tr -c 'a-z0-9_\n-' '-' | sed 's/^[-_]*//')
case $name in '' | docker | acceptance) name=matara-ce-$name ;; esac

# The ports other checkouts of this repository have taken, whether or not their stacks run.
taken=$(git -C "$ROOT" worktree list --porcelain | sed -n 's/^worktree //p' |
  while read -r tree; do cat "$tree/.env.local" 2>/dev/null || true; done |
  sed -n 's/^[A-Z_]*PORT=//p')

free_port() {
  local port=$1
  while grep -qx "$port" <<<"$taken" || (exec 3<>"/dev/tcp/127.0.0.1/$port") 2>/dev/null; do
    port=$((port + 1))
  done
  echo "$port"
}

cat >"$ENV_FILE" <<SETTINGS
MATARA_ENV_NAME=$name
MATARA_PORT=$(free_port 4100)
GITHUB_PORT=$(free_port 4200)
MIX_ENV=dev
SETTINGS
echo "created $ENV_FILE for the environment $name:"
sed 's/^/  /' "$ENV_FILE"
