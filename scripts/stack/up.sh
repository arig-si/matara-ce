#!/usr/bin/env bash
# Starts this checkout's stack and gives it what a Work Order needs. Safe to run again.
source "$(dirname "$0")/lib.sh"
source "$(dirname "$0")/bootstrap.sh"
# Another stack than the development one replaces what bootstrap.sh says about its Harness.
[ -z "${STACK_OVERRIDES:-}" ] || source "$STACK_OVERRIDES"

for tool in docker curl jq openssl; do
  command -v "$tool" >/dev/null || die "$tool is not on PATH"
done
docker info >/dev/null 2>&1 || die "the Docker daemon is not running"
load_settings
for name in matara ducktory-design-system ducktory-workbench-docker ducktory-community-extensions; do
  [ -e "$ROOT/components/$name/.git" ] || die "$name is not cloned, run task components"
done
[ -f "$ROOT/components/ducktory-workbench-docker/Dockerfile" ] ||
  die "components/ducktory-workbench-docker has no Dockerfile, run task fetch"

prepare_folders
require_harness_credentials

write_secrets
write_provider_config

echo "==> starting postgres and matara"
compose up --detach --wait postgres matara
# localhost-proxy hears of a container a moment after it starts.
curl --silent --fail --noproxy '*' --retry 30 --retry-delay 1 --retry-all-errors --output /dev/null "$MATARA_URL/favicon.ico" ||
  die "Matara does not answer at $MATARA_URL"

echo "==> preparing the owner, the Workbench Provider and the Extensions"
bootstrap_owner
bootstrap_provider
bootstrap_extension github GitHub
bootstrap_extension chatgpt ChatGPT
bootstrap_extension openai OpenAI
bootstrap_extension grok Grok
bootstrap_extension elevenlabs ElevenLabs
bootstrap_extension scenario Scenario
bootstrap_other_extensions

build_workbench_image

echo "==> starting the Workbench Provider and the Extensions"
compose up --detach ducktory-workbench-docker "${EXTENSION_SERVICES[@]}"
wait_for_provider
for service in "${EXTENSION_SERVICES[@]}"; do
  if extension_enabled "$service"; then wait_for_extension "$service"; fi
done

echo
echo "Matara runs at $BROWSER_URL (environment $NAME, MIX_ENV=$MIX_ENV)"
if [ "$MIX_ENV" = dev ]; then
  echo "Sign in as $OWNER_EMAIL by email link; the mail is at $BROWSER_URL/dev/mailbox"
else
  echo "Sign in as $OWNER_EMAIL; the password is in $SECRETS/owner-password"
fi
