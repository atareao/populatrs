#!/usr/bin/env bash
# SDD pre-flight guard (issue #93; AGENTS.md section I).
#
# Blocks an agent from reading or writing protected source files
# (backend/src/**/*.rs, frontend/src/**/*.{ts,tsx}) unless there is an active
# change proposal in openspec/changes/ carrying the .approved marker.
#
# Usage:
#   source openspec/require-proposal.sh [path ...]
#   ./openspec/require-proposal.sh [path ...]
#
# With no arguments the guard is enforced unconditionally (blanket pre-flight).
# With arguments it is enforced only if at least one argument is a protected path.
#
# Exit/return status: 0 = allowed, non-zero = blocked.
#
# Test override: OPENSPEC_REPO_ROOT points the guard at a different repo root.

_ops_repo_root() {
  if [[ -n "${OPENSPEC_REPO_ROOT:-}" ]]; then
    printf '%s\n' "$OPENSPEC_REPO_ROOT"
    return 0
  fi
  git rev-parse --show-toplevel 2>/dev/null || printf '%s\n' "$PWD"
}

_ops_rel_path() { # <root> <path> -> repo-relative path on stdout
  local root="$1" p="$2"
  p="${p#./}"
  if [[ "$p" == /* ]]; then
    p="${p#"$root"/}"
  fi
  printf '%s\n' "$p"
}

_ops_is_protected() { # <repo-relative path>
  case "$1" in
    backend/src/*.rs) return 0 ;;
    frontend/src/*.ts | frontend/src/*.tsx) return 0 ;;
  esac
  return 1
}

_ops_active_changes() { # <root> -> one absolute change dir per line
  local root="$1" base change name
  base="$root/openspec/changes"
  [[ -d "$base" ]] || return 0
  for change in "$base"/*/; do
    [[ -d "$change" ]] || continue
    name="$(basename "$change")"
    [[ "$name" == "archive" ]] && continue
    [[ -f "$change/proposal.md" ]] || continue
    printf '%s\n' "${change%/}"
  done
  return 0
}

_ops_require_proposal() {
  local enforced=0 root arg rel

  if [[ "$#" -eq 0 ]]; then
    enforced=1
  else
    root="$(_ops_repo_root)"
    for arg in "$@"; do
      rel="$(_ops_rel_path "$root" "$arg")"
      if _ops_is_protected "$rel"; then
        enforced=1
        break
      fi
    done
  fi

  [[ "$enforced" -eq 1 ]] || return 0

  root="$(_ops_repo_root)"
  local -a changes=()
  local change
  while IFS= read -r change; do
    [[ -n "$change" ]] && changes+=("$change")
  done < <(_ops_active_changes "$root")

  if [[ "${#changes[@]}" -eq 0 ]]; then
    printf 'require-proposal: BLOCKED — no active change proposal under openspec/changes/.\n' >&2
    printf '  Create one first:  openspec new change <feature>\n' >&2
    return 1
  fi

  for change in "${changes[@]}"; do
    if [[ -f "$change/.approved" ]]; then
      return 0
    fi
  done

  printf 'require-proposal: BLOCKED — active change proposal(s) present but none approved:\n' >&2
  for change in "${changes[@]}"; do
    printf '  - %s\n' "${change#"$root"/}" >&2
  done
  printf '  Get explicit user approval, then:  touch <change>/.approved\n' >&2
  return 1
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
  _ops_require_proposal "$@"
  exit $?
fi
# Sourced pre-flight: enforce unconditionally (ignore inherited positional params).
_ops_require_proposal
return $?
