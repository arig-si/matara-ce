#!/usr/bin/env bash
source "$(dirname "$0")/lib.sh"

mkdir -p "$ROOT/components"
failed=0
while read -r name url; do
  dir=$ROOT/components/$name
  if [ -e "$dir/.git" ]; then
    echo "$name: present"
    continue
  fi
  if git clone --quiet "$url" "$dir"; then
    echo "$name: cloned from $url"
  else
    echo "$name: clone from $url failed" >&2
    failed=1
  fi
done < <(components)
exit "$failed"
