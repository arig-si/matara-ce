# What `task up` creates once in a new environment. Sourced after lib.sh.

OWNER_EMAIL=owner@example.com
PROVIDER_NAME=ducktory-workbench-docker
EXTENSION=si.arig.matara.github
EXTENSION_URL=ws://matara-ext-github:8080/matara
# The services Matara connects to as Extensions.
EXTENSION_SERVICES=(matara-ext-github)

write_secrets() {
  [ -s "$SECRETS/postgres.env" ] ||
    echo "POSTGRES_PASSWORD=$(random)" | write_private "$SECRETS/postgres.env"
  [ "$MIX_ENV" != prod ] || [ -s "$SECRETS/matara-prod.env" ] || {
    echo "DATABASE_URL=ecto://matara:$(sed -n 's/^POSTGRES_PASSWORD=//p' "$SECRETS/postgres.env")@postgres/matara_prod"
    echo "SECRET_KEY_BASE=$(random)$(random)"
    echo "MATARA_SECRETS_KEY=$(random)"
  } | write_private "$SECRETS/matara-prod.env"
  # Docker would make a directory of a mounted file that does not exist.
  [ -e "$SECRETS/provider-token" ] || : | write_private "$SECRETS/provider-token"
}

require_harness_credentials() {
  grep -qE '^(CLAUDE_CODE_OAUTH_TOKEN|ANTHROPIC_API_KEY)=.' "$SECRETS/harnesses/claude-code.env" 2>/dev/null ||
    die "Claude Code has no credentials in $SECRETS/harnesses/claude-code.env: run task login -- claude"
}

build_workbench_image() {
  docker image inspect "$COMPOSE_PROJECT_NAME-workbench-claude-code:latest" >/dev/null 2>&1 ||
    compose build workbench-claude-code
}

# The provider's configuration from `offers` down.
offers_and_harnesses() {
  cat <<YAML
offers:
  - name: matara-workbench
    labels: { os: linux }
    capacity: 12
    image: $COMPOSE_PROJECT_NAME-workbench-claude-code:latest
harnesses:
  claude-code:
    command: [/opt/matara/bin/claude-agent-acp]
    env_file: /etc/matara/harnesses/claude-code.env
YAML
}

write_provider_config() {
  write_private "$STACK_DIR/config/provider.yaml" <<YAML
matara_url: ws://matara:$MATARA_PORT/workbench-provider/v1/socket
token_file: /etc/matara/provider-token
workbenches:
  network: $NAME-workbenches
  labels:
    com.docker.compose.project: $NAME-workbenches
$(offers_and_harnesses)
YAML
  PROVIDER_CONFIG_DIGEST=$(openssl dgst -sha256 -r "$STACK_DIR/config/provider.yaml" | cut -d' ' -f1)
  export PROVIDER_CONFIG_DIGEST
}

bootstrap_owner() {
  if [ -s "$SECRETS/owner-token" ] && api GET '/floors?limit=1' >/dev/null 2>&1; then
    return
  fi
  local answer
  if [ "$MIX_ENV" = dev ]; then
    answer=$(compose exec -T matara mix run --no-start -e \
      "MataraOps.Release.first_owner([\"$OWNER_EMAIL\"])")
  else
    answer=$(compose exec -T matara bin/first-owner "$OWNER_EMAIL")
  fi
  local password token
  password=$(sed -n 's/^Password: //p' <<<"$answer")
  token=$(sed -n 's/^Token: //p' <<<"$answer")
  [ -n "$password" ] && [ -n "$token" ] || die "Matara did not return the owner's password and token"
  echo "$password" | write_private "$SECRETS/owner-password"
  echo "$token" | write_private "$SECRETS/owner-token"
}

bootstrap_provider() {
  local id token
  id=$(api GET /workbench-providers | jq -r --arg name "$PROVIDER_NAME" '.data[] | select(.name == $name).id')
  if [ -z "$id" ]; then
    id=$(api POST /workbench-providers "{\"name\":\"$PROVIDER_NAME\"}" | jq -er .data.id)
    : | write_private "$SECRETS/provider-token"
  fi
  echo "$id" >"$STACK_DIR/config/provider-id"
  [ ! -s "$SECRETS/provider-token" ] || return 0
  token=$(api POST "/workbench-providers/$id/tokens" '{"name":"stack"}' | jq -er .data.token)
  echo "$token" | write_private "$SECRETS/provider-token"
}

bootstrap_extension() {
  local registered key owner_key
  registered=$(api GET '/extensions?limit=100' | jq -r --arg id "$EXTENSION" '.data[] | select(.identifier == $id).websocket_url')
  [ "$registered" != "$EXTENSION_URL" ] || [ ! -s "$SECRETS/extension-github.env" ] || return 0
  # Registering again replaces Matara's key; the owner key of an earlier registration stays.
  owner_key=$(sed -n 's/^MATARA_EXTENSION_OWNER_KEY=//p' "$SECRETS/extension-github.env" 2>/dev/null || true)
  key=$(api PUT "/extensions/$EXTENSION" "{\"websocket_url\":\"$EXTENSION_URL\"}" | jq -er .data.key)
  {
    echo "MATARA_EXTENSION_KEY=$key"
    echo "MATARA_EXTENSION_OWNER_KEY=${owner_key:-$(random)}"
  } | write_private "$SECRETS/extension-github.env"
}

# Registers what another stack than the development one adds.
bootstrap_other_extensions() { :; }

# Matara starts no Work Item until then. It retries at most every 30 seconds.
wait_for_extension() {
  local service=$1 deadline=$((SECONDS + 90))
  until compose logs --no-log-prefix "$service" 2>&1 |
    grep -E 'Matara (connected|disconnected)' | tail -n 1 | grep -q 'Matara connected'; do
    [ "$SECONDS" -lt "$deadline" ] ||
      die "Matara did not connect to $service, see: docker logs $COMPOSE_PROJECT_NAME-$service-1"
    sleep 1
  done
  echo "Matara is connected to $service"
}

wait_for_provider() {
  local id deadline=$((SECONDS + 60))
  id=$(cat "$STACK_DIR/config/provider-id")
  until [ "$(api GET "/workbench-providers/$id" | jq -r .data.connected)" = true ]; do
    [ "$SECONDS" -lt "$deadline" ] ||
      die "the Workbench Provider did not connect, see: docker logs $COMPOSE_PROJECT_NAME-ducktory-workbench-docker-1"
    sleep 1
  done
  echo "the Workbench Provider is connected"
}
