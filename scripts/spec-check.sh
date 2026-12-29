#!/bin/bash
# Lists every rule in the specs with the number of tests that check it.
# Rules without a test have to be marked "by hand" in their spec.
set -euo pipefail
cd "$(dirname "$0")/.."

missing=0
for spec in specs/[0-9]*.md; do
  echo "$spec"
  by_hand=$(sed -n '/^## Checked by/,$p' "$spec")
  for rule in $(grep -oE '^\| [A-Z]+-[0-9]+ ' "$spec" | tr -d '| '); do
    count=$({ grep -rhoE "\"$rule:" LipiciKit/Tests || true; } | wc -l | tr -d ' ')
    note=""
    if grep -qE "$rule([^0-9]|$)" <<<"$by_hand"; then note="by hand"; fi
    if [ "$count" = 0 ] && [ -z "$note" ]; then
      note="NOT CHECKED"
      missing=$((missing + 1))
    fi
    printf '  %-10s %2s tests  %s\n' "$rule" "$count" "$note"
  done
done
echo
echo "$missing rules are not checked."
