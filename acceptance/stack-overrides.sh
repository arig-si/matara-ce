# What the acceptance stack changes in scripts/stack/bootstrap.sh: its Harness dials the suite's
# stand-in for an agent, so it needs no model credential, and it has a stand-in Extension of its own
# (compose.yaml). Sourced by scripts/stack/up.sh.

require_harness_credentials() { :; }

EXTENSION_SERVICES+=(stand-in-extension)

# The stand-in takes any key, so the one Matara returns is not kept.
bootstrap_other_extensions() {
  api PUT /extensions/com.example.acceptance '{"title":"Stand-in","websocket_url":"ws://stand-in-extension:8080"}' >/dev/null
}

build_workbench_image() {
  docker build --quiet --tag "$COMPOSE_PROJECT_NAME-workbench:latest" "$ROOT/acceptance/workbench"
}

offers_and_harnesses() {
  cat <<YAML
offers:
  - name: matara-workbench
    labels: { os: linux }
    capacity: 50
    image: $COMPOSE_PROJECT_NAME-workbench:latest
harnesses:
  # The suite writes the env_file when it starts. The header shows the stand-in what Setup left.
  stand-in:
    command:
      - sh
      - -c
      - 'exec websocat -t -E --buffer-size 10000000 --header="Authorization: Bearer \$STAND_IN_SECRET" --header="X-Stand-In-Workbench: \$(hostname)" --header="X-Stand-In-Notes: \$(base64 -w0 notes.txt 2>/dev/null)" "\$STAND_IN_URL"'
    env_file: /etc/matara/harnesses/stand-in.env
YAML
}
