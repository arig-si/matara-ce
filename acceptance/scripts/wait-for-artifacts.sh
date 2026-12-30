#!/usr/bin/env bash
# Waits for what the acceptance suite downloads in GitHub Actions: the command of matara-cli and the
# images of the components its stack runs, for the commits checked out in components/. The CI of
# their main branches publishes them a few minutes after a commit lands.
source "$(dirname "$0")/../../scripts/lib.sh"
source "$(dirname "$0")/../../scripts/images.sh"

COMPONENTS=(matara-cli matara ducktory-workbench-docker ducktory-community-extensions)
TIMEOUT=${WAIT_TIMEOUT:-900}
INTERVAL=${WAIT_INTERVAL:-15}
NO_RUN_GRACE=${WAIT_NO_RUN_GRACE:-180}
PUBLISH_GRACE=${WAIT_PUBLISH_GRACE:-120}

published() {
  oras manifest fetch "ghcr.io/arig-si/$1:$2" >/dev/null 2>&1
}

# Prints "<status> <conclusion> <url>" of the CI run of a push to main at the commit, or nothing.
ci_run() {
  gh api "repos/arig-si/$1/actions/workflows/ci.yml/runs?head_sha=$2&event=push&branch=main" \
    --jq '.workflow_runs[0] | select(. != null) | "\(.status) \(.conclusion // "none") \(.html_url)"' 2>/dev/null || true
}

for tool in oras gh; do
  command -v "$tool" >/dev/null || die "$tool is not on PATH"
done
require_cloned "${COMPONENTS[@]}"

declare -A sha pending_since
for name in "${COMPONENTS[@]}"; do
  rev=$(revision "$name")
  case $rev in
    *-dirty) die "$name: the checkout has changes" ;;
  esac
  sha[$name]=$rev
done

missing=("${COMPONENTS[@]}")
started=$SECONDS
while :; do
  still=()
  for name in "${missing[@]}"; do
    if published "$name" "${sha[$name]}"; then
      echo "==> $name: published for ${sha[$name]}"
      continue
    fi
    read -r status conclusion url <<<"$(ci_run "$name" "${sha[$name]}")"
    status=${status-}
    conclusion=${conclusion-}
    url=${url-}
    case $status in
      "")
        : "${pending_since[$name]:=$SECONDS}"
        [ $((SECONDS - pending_since[$name])) -lt "$NO_RUN_GRACE" ] ||
          die "$name at commit ${sha[$name]}: no CI run was started on main for this commit, so nothing will be published"
        ;;
      completed)
        [ "$conclusion" = success ] ||
          die "$name at commit ${sha[$name]}: its CI run $conclusion, so nothing will be published: $url"
        : "${pending_since[$name]:=$SECONDS}"
        [ $((SECONDS - pending_since[$name])) -lt "$PUBLISH_GRACE" ] ||
          die "$name at commit ${sha[$name]}: its CI run succeeded but ghcr.io/arig-si/$name:${sha[$name]} is not there: $url"
        ;;
      *) unset 'pending_since[$name]' ;;
    esac
    still+=("$name")
  done
  missing=("${still[@]}")
  [ ${#missing[@]} -gt 0 ] || { echo "==> everything is published"; exit 0; }

  waited=$((SECONDS - started))
  if [ "$waited" -ge "$TIMEOUT" ]; then
    list=
    for name in "${missing[@]}"; do list+=" $name@${sha[$name]}"; done
    die "gave up after ${waited}s, still missing:$list"
  fi
  echo "==> waiting (${waited}s) for: ${missing[*]}"
  sleep "$INTERVAL"
done
