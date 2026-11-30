set -euo pipefail

ROOT=$(git rev-parse --show-toplevel)

die() { echo "error: $*" >&2; exit 1; }

# Prints "<name> <url>" for every component in components.yaml.
components() {
  awk '
    /^[[:space:]]*-[[:space:]]*name:/ { sub(/.*name:[[:space:]]*/, ""); name = $0 }
    /^[[:space:]]*url:/ { sub(/.*url:[[:space:]]*/, ""); print name, $0 }
  ' "$ROOT/components.yaml"
}
