# The settings, secrets and compose project of this checkout's stack. Sourced.
source "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

ENV_FILE=${STACK_SETTINGS:-$ROOT/.env.local}

setting() { sed -n "s/^$1=//p" "$ENV_FILE" | tail -1; }

load_settings() {
  [ -f "$ENV_FILE" ] || die "$ENV_FILE is missing, run task setup"
  NAME=$(setting MATARA_ENV_NAME)
  MATARA_PORT=$(setting MATARA_PORT)
  MATARA_HOST=$(setting MATARA_HOST)
  MATARA_HOST=${MATARA_HOST:-localhost}
  MIX_ENV=$(setting MIX_ENV)
  [[ $NAME =~ ^[a-z0-9][a-z0-9_-]*$ ]] || die "MATARA_ENV_NAME in $ENV_FILE must be lower case letters, digits, - and _"
  [[ $MATARA_PORT =~ ^[0-9]+$ ]] || die "MATARA_PORT in $ENV_FILE must be a port number"
  [[ $MATARA_HOST =~ ^([a-z0-9-]+\.)?localhost$ ]] || die "MATARA_HOST in $ENV_FILE must be localhost or <name>.localhost"
  [[ $MIX_ENV == dev || $MIX_ENV == prod ]] || die "MIX_ENV in $ENV_FILE must be dev or prod"
  STACK_DIR=$HOME/.matara/$NAME
  SECRETS=$STACK_DIR/secrets
  MATARA_URL=http://localhost:$MATARA_PORT
  BROWSER_URL=http://$MATARA_HOST:$MATARA_PORT
  PUBLIC_SCHEME=http
  PUBLIC_PORT=$MATARA_PORT
  COMPOSE_PROJECT_NAME=matara-ce-$NAME
  MATARA_ENV_NAME=$NAME
  export MATARA_ENV_NAME MATARA_HOST MATARA_PORT PUBLIC_SCHEME PUBLIC_PORT MIX_ENV STACK_DIR COMPOSE_PROJECT_NAME
}

# portless (https://portless.sh), where it is installed, opens Matara at MATARA_HOST without a port.
use_portless() {
  [ "$MATARA_HOST" != localhost ] && command -v portless >/dev/null || return 0
  local name=${MATARA_HOST%.localhost} url
  portless alias "$name" "$MATARA_PORT" >/dev/null || return 0
  url=$(portless get "$name" --no-worktree)
  # Its proxy may be off, and its certificate not trusted yet.
  curl --silent --head --insecure --noproxy '*' "$url" | grep -i '^x-portless:' >/dev/null || return 0
  BROWSER_URL=$url
  PUBLIC_SCHEME=${url%%://*}
  if [[ $url =~ :([0-9]+)$ ]]; then PUBLIC_PORT=${BASH_REMATCH[1]}
  elif [ "$PUBLIC_SCHEME" = https ]; then PUBLIC_PORT=443
  else PUBLIC_PORT=80; fi
}

compose() {
  docker compose --project-directory "$ROOT/stack" \
    -f "$ROOT/stack/compose.yaml" -f "$ROOT/stack/compose.$MIX_ENV.yaml" \
    ${STACK_COMPOSE_FILE:+-f "$STACK_COMPOSE_FILE"} "$@"
}

private_dir() { mkdir -p "$1" && chmod 700 "$1"; }

# Writes standard input to a file only its owner can read, keeping the file's inode: containers mount it.
write_private() {
  (umask 077 && cat >"$1")
  chmod 600 "$1"
}

random() { openssl rand -hex 32; }

prepare_folders() {
  private_dir "$HOME/.matara"
  private_dir "$STACK_DIR"
  private_dir "$STACK_DIR/config"
  private_dir "$SECRETS"
  private_dir "$SECRETS/harnesses"
}

# Calls the REST API as the owner: api METHOD PATH [JSON]. The token never appears in a command line.
api() {
  local method=$1 path=$2 body=${3:-}
  local -a data=()
  [ -z "$body" ] || data=(--header 'Content-Type: application/json' --data "$body")
  printf 'header = "Authorization: Bearer %s"\n' "$(cat "$SECRETS/owner-token")" |
    curl --config - --silent --show-error --fail-with-body --noproxy '*' --request "$method" \
      ${data[@]+"${data[@]}"} "$MATARA_URL/rest/v1$path"
}
