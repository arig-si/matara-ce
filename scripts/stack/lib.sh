# The settings, secrets and compose project of this checkout's stack. Sourced.
source "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

ENV_FILE=${STACK_SETTINGS:-$ROOT/.env.local}

setting() { sed -n "s/^$1=//p" "$ENV_FILE" | tail -1; }

load_settings() {
  [ -f "$ENV_FILE" ] || die "$ENV_FILE is missing, run task setup"
  NAME=$(setting MATARA_ENV_NAME)
  MATARA_HOST=$(setting MATARA_HOST)
  MATARA_HOST=${MATARA_HOST:-${NAME//_/-}.localhost}
  # Only the acceptance stack publishes a port. The others are behind the proxy, on port 80.
  MATARA_PORT=$(setting MATARA_PUBLISHED_PORT)
  MATARA_PORT=${MATARA_PORT:-80}
  MIX_ENV=$(setting MIX_ENV)
  [[ $NAME =~ ^[a-z0-9][a-z0-9_-]*$ ]] || die "MATARA_ENV_NAME in $ENV_FILE must be lower case letters, digits, - and _"
  [[ $MATARA_HOST =~ ^([a-z0-9-]+\.)?localhost$ ]] || die "MATARA_HOST in $ENV_FILE must be localhost or <name>.localhost"
  [[ $MIX_ENV == dev || $MIX_ENV == prod ]] || die "MIX_ENV in $ENV_FILE must be dev or prod"
  STACK_DIR=$HOME/.matara/$NAME
  SECRETS=$STACK_DIR/secrets
  MATARA_URL=http://$MATARA_HOST
  [ "$MATARA_PORT" = 80 ] || MATARA_URL+=:$MATARA_PORT
  COMPOSE_PROJECT_NAME=matara-ce-$NAME
  MATARA_ENV_NAME=$NAME
  export MATARA_ENV_NAME MATARA_HOST MATARA_PORT MIX_ENV STACK_DIR COMPOSE_PROJECT_NAME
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
