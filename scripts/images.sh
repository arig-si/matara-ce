# Builds the images of components from their checkouts. Sourced after lib.sh.

require_cloned() {
  local name
  for name; do
    [ -e "$ROOT/components/$name/.git" ] || die "$name is not cloned, run task components"
  done
}

# The commit checked out in a component, marked when the working tree differs from it.
revision() {
  local dir=$ROOT/components/$1 sha
  sha=$(git -C "$dir" rev-parse HEAD)
  [ -z "$(git -C "$dir" status --porcelain)" ] || sha=$sha-dirty
  echo "$sha"
}

# The tag a component's image is built under.
image() {
  local rev
  rev=$(revision "$1")
  case $rev in
    *-dirty) echo "matara-local/$1:${rev:0:12}-dirty" ;;
    *) echo "matara-local/$1:${rev:0:12}" ;;
  esac
}

build_images() {
  local name tag
  for name; do
    tag=$(image "$name")
    echo "==> building $tag"
    # Without provenance, an unchanged checkout builds the same image ID, so nothing is restarted for it.
    docker build --quiet --provenance=false \
      --label "org.opencontainers.image.revision=$(revision "$name")" \
      --tag "$tag" "$ROOT/components/$name"
  done
}
