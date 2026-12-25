#!/usr/bin/env bash
# Runs every openspec/tests/*.test.sh and reports a PASS/FAIL summary.
set -uo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fail=0

for t in "$here"/*.test.sh; do
  [[ -e "$t" ]] || continue
  name="$(basename "$t")"
  printf '==> %s\n' "$name"
  if bash "$t"; then
    printf 'PASS %s\n\n' "$name"
  else
    printf 'FAIL %s\n\n' "$name"
    fail=1
  fi
done

[[ "$fail" -eq 0 ]] && printf 'ALL TESTS PASSED\n' || printf 'TESTS FAILED\n'
exit "$fail"
