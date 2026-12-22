#!/usr/bin/env bash
# Starts this checkout's stack and gives it what a Work Order needs. Safe to run again.
source "$(dirname "$0")/lib.sh"
source "$(dirname "$0")/bootstrap.sh"

for tool in docker curl jq openssl; do
  command -v "$tool" >/dev/null || die "$tool is not on PATH"
done
docker info >/dev/null 2>&1 || die "the Docker daemon is not running"
load_settings
for name in matara ducktory-design-system ducktory-workbench-docker matara-ext-github; do
  [ -e "$ROOT/components/$name/.git" ] || die "$name is not cloned, run task components"
done
[ -f "$ROOT/components/ducktory-workbench-docker/Dockerfile" ] ||
  die "components/ducktory-workbench-docker has no Dockerfile, run task fetch"

prepare_folders
grep -qE '^(CLAUDE_CODE_OAUTH_TOKEN|ANTHROPIC_API_KEY)=.' "$SECRETS/harnesses/claude-code.env" 2>/dev/null ||
  die "Claude Code has no credentials in $SECRETS/harnesses/claude-code.env: run task login -- claude"

write_secrets
write_provider_config

echo "==> starting postgres and matara"
compose up --detach --wait postgres matara

echo "==> preparing the owner, the Workbench Provider and the GitHub Extension"
bootstrap_owner
bootstrap_provider
bootstrap_extension

docker image inspect "$COMPOSE_PROJECT_NAME-workbench-claude-code:latest" >/dev/null 2>&1 ||
  compose build workbench-claude-code

echo "==> starting the Workbench Provider and the GitHub Extension"
compose up --detach ducktory-workbench-docker matara-ext-github
wait_for_provider

echo
echo "Matara runs at $MATARA_URL (environment $NAME, MIX_ENV=$MIX_ENV)"
if [ "$MIX_ENV" = dev ]; then
  echo "Sign in as $OWNER_EMAIL by email link; the mail is at $MATARA_URL/dev/mailbox"
else
  echo "Sign in as $OWNER_EMAIL; the password is in $SECRETS/owner-password"
fi
