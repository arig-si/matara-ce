#!/usr/bin/env bash
source "$(dirname "$0")/lib.sh"

while read -r name url; do
  dir=$ROOT/components/$name
  [ -e "$dir/.git" ] || { echo "$name: not cloned, run task components"; continue; }
  [ "$(git -C "$dir" remote get-url origin)" = "$url" ] || git -C "$dir" remote set-url origin "$url"
  if ! git -C "$dir" fetch --quiet origin; then
    echo "$name: fetch failed"
    continue
  fi
  git -C "$dir" rev-parse --verify --quiet origin/main >/dev/null || { echo "$name: origin has no main"; continue; }
  branch=$(git -C "$dir" symbolic-ref --quiet --short HEAD || echo "detached HEAD")
  ahead=$(git -C "$dir" rev-list --count main..origin/main 2>/dev/null || echo "?")
  local_only=$(git -C "$dir" rev-list --count origin/main..main 2>/dev/null || echo 0)
  if [ "$branch" != main ]; then
    echo "$name: on $branch, main is $ahead ahead"
  elif [ -n "$(git -C "$dir" status --porcelain)" ]; then
    echo "$name: uncommitted changes, main is $ahead ahead"
  elif [ "$ahead" = 0 ]; then
    if [ "$local_only" = 0 ]; then echo "$name: up to date"; else echo "$name: up to date, $local_only local commits not on origin"; fi
  elif [ "$local_only" != 0 ]; then
    echo "$name: main has diverged, origin is $ahead ahead and $local_only behind"
  else
    git -C "$dir" merge --quiet --ff-only origin/main
    echo "$name: fast-forwarded $ahead commits to $(git -C "$dir" rev-parse --short HEAD)"
  fi
done < <(components)
