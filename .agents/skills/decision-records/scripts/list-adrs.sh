#!/usr/bin/env bash
# List the ADRs in a directory (default docs/adr) from their frontmatter: number, status, title, summary.
# --json prints them as a JSON array instead.
set -euo pipefail

json=false
if [[ "${1:-}" == "--json" ]]; then json=true; shift; fi
dir="${1:-docs/adr}"

shopt -s nullglob
files=("$dir"/[0-9][0-9][0-9][0-9]-*.md)

# One JSON object per ADR: the frontmatter's key: value lines, plus the number and the file.
for f in "${files[@]}"; do
  awk 'NR == 1 && $0 != "---" { exit } NR > 1 && $0 == "---" { exit } NR > 1 { print }' "$f" |
    jq -R -s --arg file "$f" --arg number "$(basename "$f" | cut -c1-4)" '
      ([34, 39] | map([.] | implode) | join("")) as $quotes
      | split("\n")
      | map(capture("^(?<k>[A-Za-z_-]+):\\s*(?<v>.*)$")? | {(.k): (.v | sub("^[\($quotes)]|[\($quotes)]$"; ""; "g"))})
      | add // {}
      | {number: $number, status, title, summary, file: $file}'
done | jq -s '.' | if $json; then cat; else jq -r --arg dir "$dir" '
  if length == 0 then "no ADRs in \($dir)"
  else .[] | "ADR-\(.number) · \(.status // "(no status)") · \(.title // "(no title)") · \(.file)"
             + (if .summary then "\n  \(.summary)" else "" end)
  end'; fi
