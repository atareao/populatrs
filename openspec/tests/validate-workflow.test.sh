#!/usr/bin/env bash
# Dependency-free tests for openspec/validate-workflow.sh (issue #93).
set -uo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCRIPT="$HERE/../validate-workflow.sh"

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

make_dir() { mktemp -d "${TMPDIR:-/tmp}/ops-wf.XXXXXX"; }

write_ci() { # <dir>
  cat > "$1/ci.yml" <<'YAML'
name: CI
on: [push]
jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - run: echo hi
YAML
}

write_release() { # <dir> <contents-value> <actions-value>
  cat > "$1/release-prepare.yml" <<YAML
name: Release Prepare
on:
  push:
    branches: [main]
permissions:
  contents: $2
  actions: $3
jobs:
  prepare:
    runs-on: ubuntu-latest
    steps:
      - run: echo hi
YAML
}

write_sc2086() { # <dir> : a run step with an unquoted expansion (SC2086)
  cat > "$1/nit.yml" <<'YAML'
name: Nit
on: [push]
jobs:
  b:
    runs-on: ubuntu-latest
    steps:
      - run: echo hi >> $GITHUB_ENV
YAML
}

run() { # <dir> -> echoes exit status
  bash "$SCRIPT" "$1" >/dev/null 2>&1
  echo $?
}

run_flags() { # <dir> [flags...] -> echoes exit status
  local d="$1"
  shift
  bash "$SCRIPT" "$d" "$@" >/dev/null 2>&1
  echo $?
}

# --- happy path -------------------------------------------------------------
d="$(make_dir)"; write_ci "$d"; write_release "$d" write write
assert_allowed "clean workflows -> pass" "$(run "$d")"

# --- GH_PAT assertion -------------------------------------------------------
d="$(make_dir)"; write_ci "$d"; write_release "$d" write write
# shellcheck disable=SC2016  # literal GitHub expression, not a shell expansion
gh_pat='${{ secrets.GH_PAT }}'
printf '\n# bad\nenv:\n  T: %s\n' "$gh_pat" >> "$d/release-prepare.yml"
assert_blocked "secrets.GH_PAT present -> fail" "$(run "$d")"

# --- permissions assertions -------------------------------------------------
d="$(make_dir)"; write_ci "$d"; write_release "$d" write read
assert_blocked "missing actions: write -> fail" "$(run "$d")"

d="$(make_dir)"; write_ci "$d"; write_release "$d" read write
assert_blocked "missing contents: write -> fail" "$(run "$d")"

# --- actionlint -------------------------------------------------------------
if command -v actionlint >/dev/null 2>&1; then
  d="$(make_dir)"; write_release "$d" write write
  printf 'name: Bad\non: [push\n' > "$d/broken.yml"
  assert_blocked "invalid workflow -> actionlint fails" "$(run "$d")"

  d="$(make_dir)"; write_release "$d" write write; write_sc2086 "$d"
  assert_blocked "shellcheck finding -> fail by default" "$(run "$d")"
  assert_allowed "shellcheck finding + --no-shellcheck -> pass" "$(run_flags "$d" --no-shellcheck)"
else
  printf '  skip actionlint tests (actionlint not installed)\n'
fi

# --- sourced usage must not kill the caller shell ---------------------------
d="$(make_dir)"; write_ci "$d"; write_release "$d" write read
out="$(bash -c 'source "$1" "$2"; rc=$?; echo "rc=$rc alive=yes"' _ "$SCRIPT" "$d" 2>/dev/null)"
if [[ "$out" == *alive=yes* ]]; then
  ok "sourced failure keeps the shell alive"
else
  ko "sourced failure keeps the shell alive ($out)"
fi

printf '  results: %d passed, %d failed\n' "$pass" "$fail"
[[ "$fail" -eq 0 ]]
