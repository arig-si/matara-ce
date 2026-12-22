#!/usr/bin/env bash
# Grants every Floor to the stack's Workbench Provider.
source "$(dirname "$0")/lib.sh"
load_settings
[ -s "$STACK_DIR/config/provider-id" ] || die "no Workbench Provider yet, run task up"

floors='[]'
after=
while :; do
  page=$(api GET "/floors?limit=100${after:+&after=$after}")
  floors=$(jq -c --argjson page "$page" '. + [$page.data[] | {floor_id: .id}]' <<<"$floors")
  after=$(jq -r '.next_after // empty' <<<"$page")
  [ -n "$after" ] || break
done
api PATCH "/workbench-providers/$(cat "$STACK_DIR/config/provider-id")" "{\"floor_grants\":$floors}" >/dev/null
echo "granted $(jq length <<<"$floors") Floors to the Workbench Provider"
