# The Ducktory Harness with no model of its own: the Station names the Extension that has one.
require_harness_credentials() { :; }

build_workbench_image() {
  docker build --quiet --tag "$COMPOSE_PROJECT_NAME-workbench:latest" "$ROOT/acceptance/workbench"
}

offers_and_harnesses() {
  cat <<YAML
offers:
  - name: matara-workbench
    labels: { os: linux }
    capacity: 4
    image: $COMPOSE_PROJECT_NAME-workbench:latest
harnesses:
  ducktory:
    data_dir: /var/lib/ducktory
YAML
}
