#!/usr/bin/env bash
# CI workflow pre-flight (issue #93; motivated by issue #86).
#
# Lints the GitHub workflows with actionlint and asserts repository invariants:
#   1. actionlint passes over every workflow file in the directory.
#   2. No secrets.GH_PAT reference remains in any workflow.
#   3. release-prepare.yml declares contents: write and actions: write.
#
# Usage:
#   source openspec/validate-workflow.sh [workflows-dir] [--require-actionlint]
#   ./openspec/validate-workflow.sh [workflows-dir] [--require-actionlint]
#
# Default workflows directory: .github/workflows
# Exit/return status: 0 = all checks pass, non-zero = first failing check.

_ops_validate_workflows() {
  local dir=".github/workflows" require_actionlint=0 use_shellcheck=1

  while [[ "$#" -gt 0 ]]; do
    case "$1" in
      --require-actionlint) require_actionlint=1; shift ;;
      --shellcheck) use_shellcheck=1; shift ;;
      --no-shellcheck) use_shellcheck=0; shift ;;
      -h | --help)
        printf 'usage: validate-workflow.sh [workflows-dir] [--require-actionlint] [--no-shellcheck]\n'
        return 0
        ;;
      -*) printf 'validate-workflow: unknown option: %s\n' "$1" >&2; return 2 ;;
      *) dir="$1"; shift ;;
    esac
  done

  if [[ ! -d "$dir" ]]; then
    printf 'validate-workflow: workflows directory not found: %s\n' "$dir" >&2
    return 1
  fi

  local rc=0 hits perms rp
  local -a files=()
  local f

  while IFS= read -r f; do
    files+=("$f")
  done < <(find "$dir" -maxdepth 1 -type f \( -name '*.yml' -o -name '*.yaml' \) | sort)

  # 1. actionlint (only accepts files, so expand the directory ourselves).
  #    The shellcheck integration is ENABLED by default; pass --no-shellcheck to
  #    disable it for the rare case where a finding is intentionally accepted.
  local -a aflags=()
  if [[ "$use_shellcheck" -eq 0 ]]; then aflags=(-shellcheck=); fi
  if command -v actionlint >/dev/null 2>&1; then
    if [[ "${#files[@]}" -gt 0 ]] && ! actionlint "${aflags[@]}" "${files[@]}"; then
      printf 'validate-workflow: actionlint reported problems in %s\n' "$dir" >&2
      rc=1
    fi
  elif [[ "$require_actionlint" -eq 1 ]]; then
    printf 'validate-workflow: actionlint is required but not installed\n' >&2
    rc=1
  else
    printf 'validate-workflow: WARNING — actionlint not installed; skipping lint\n' >&2
  fi

  # 2. forbidden personal access token secret
  hits="$(grep -RIn --include='*.yml' --include='*.yaml' -e 'secrets\.GH_PAT' "$dir" 2>/dev/null || true)"
  if [[ -n "$hits" ]]; then
    printf 'validate-workflow: forbidden secrets.GH_PAT reference(s):\n%s\n' "$hits" >&2
    rc=1
  fi

  # 3. release workflow permissions
  rp="$dir/release-prepare.yml"
  if [[ -f "$rp" ]]; then
    perms="$(awk '/^permissions:/{f=1;next} f&&/^[^[:space:]]/{f=0} f' "$rp")"
    if ! printf '%s\n' "$perms" | grep -qE '(^|[[:space:]])contents:[[:space:]]*write'; then
      printf 'validate-workflow: %s must declare "contents: write" in permissions:\n' "$rp" >&2
      rc=1
    fi
    if ! printf '%s\n' "$perms" | grep -qE '(^|[[:space:]])actions:[[:space:]]*write'; then
      printf 'validate-workflow: %s must declare "actions: write" in permissions:\n' "$rp" >&2
      rc=1
    fi
  else
    printf 'validate-workflow: release-prepare.yml not found in %s\n' "$dir" >&2
    rc=1
  fi

  return "$rc"
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
  _ops_validate_workflows "$@"
  exit $?
fi
_ops_validate_workflows "$@"
return $?
