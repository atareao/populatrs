#!/usr/bin/env bash
# Dependency-free tests for openspec/require-proposal.sh (issue #93).
set -uo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCRIPT="$HERE/../require-proposal.sh"

pass=0
fail=0
ok() { pass=$((pass + 1)); printf '  ok   %s\n' "$1"; }
ko() { fail=$((fail + 1)); printf '  FAIL %s\n' "$1"; }
assert_blocked() { # <desc> <exit-status>
  if [[ "$2" -ne 0 ]]; then ok "$1"; else ko "$1 (expected non-zero, got $2)"; fi
}
assert_allowed() { # <desc> <exit-status>
  if [[ "$2" -eq 0 ]]; then ok "$1"; else ko "$1 (expected 0, got $2)"; fi
}

make_root() { mktemp -d "${TMPDIR:-/tmp}/ops-guard.XXXXXX"; }

add_change() { # <root> <name> <yes|no>
  local root="$1" name="$2" approved="${3:-no}"
  mkdir -p "$root/openspec/changes/$name"
  printf '# proposal\n' > "$root/openspec/changes/$name/proposal.md"
  if [[ "$approved" == yes ]]; then : > "$root/openspec/changes/$name/.approved"; fi
}

run() { # <root> [args...] -> echoes exit status
  local root="$1"
  shift
  OPENSPEC_REPO_ROOT="$root" bash "$SCRIPT" "$@" >/dev/null 2>&1
  echo $?
}

# --- no arguments: blanket enforcement --------------------------------------
r="$(make_root)"
assert_blocked "no args + no active change -> blocked" "$(run "$r")"

r="$(make_root)"; add_change "$r" my-feat no
assert_blocked "no args + active unapproved -> blocked" "$(run "$r")"

r="$(make_root)"; add_change "$r" my-feat yes
assert_allowed "no args + approved change -> allowed" "$(run "$r")"

# --- path arguments: scoped enforcement -------------------------------------
r="$(make_root)"
assert_blocked "protected backend path -> blocked" "$(run "$r" backend/src/main.rs)"

r="$(make_root)"
assert_blocked "protected frontend .tsx -> blocked" "$(run "$r" frontend/src/App.tsx)"

r="$(make_root)"
assert_blocked "protected frontend .ts -> blocked" "$(run "$r" frontend/src/lib.ts)"

r="$(make_root)"
assert_allowed "non-source path -> allowed" "$(run "$r" docs/readme.md)"

r="$(make_root)"; add_change "$r" my-feat yes
assert_allowed "protected path + approved -> allowed" "$(run "$r" backend/src/lib.rs)"

# --- archive/ is not an active change ---------------------------------------
r="$(make_root)"
mkdir -p "$r/openspec/changes/archive/2020-01-01-old"
printf '# p\n' > "$r/openspec/changes/archive/2020-01-01-old/proposal.md"
assert_blocked "archive-only -> blocked (not active)" "$(run "$r")"

# --- sourced usage must not kill the caller shell ---------------------------
r="$(make_root)"
out="$(OPENSPEC_REPO_ROOT="$r" bash -c 'source "$1"; rc=$?; echo "rc=$rc alive=yes"' _ "$SCRIPT" 2>/dev/null)"
if [[ "$out" == *alive=yes* ]]; then
  ok "sourced failure keeps the shell alive"
else
  ko "sourced failure keeps the shell alive ($out)"
fi
if [[ "$out" == *"rc=0"* ]]; then
  ko "sourced failure reports non-zero (got rc=0)"
else
  ok "sourced failure reports non-zero"
fi

printf '  results: %d passed, %d failed\n' "$pass" "$fail"
[[ "$fail" -eq 0 ]]
