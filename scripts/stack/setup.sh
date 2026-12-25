#!/usr/bin/env bash
# Creates .env.local with this checkout's stack settings, when it is missing.
source "$(dirname "$0")/lib.sh"

[ ! -f "$ENV_FILE" ] || exit 0

name=$(basename "$ROOT" | tr '[:upper:]' '[:lower:]' | tr -c 'a-z0-9_\n-' '-' | sed 's/^[-_]*//')
case $name in '' | docker | acceptance) name=matara-ce-$name ;; esac

cat >"$ENV_FILE" <<SETTINGS
MATARA_ENV_NAME=$name
MATARA_HOST=${name//_/-}.localhost
MIX_ENV=dev
SETTINGS
echo "created $ENV_FILE for the environment $name:"
sed 's/^/  /' "$ENV_FILE"
