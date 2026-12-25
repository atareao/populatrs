# Design

## Context
The `ci/workflow-validation` capability ships `openspec/validate-workflow.sh`, whose actionlint
invocation disabled the shellcheck integration by default to avoid two pre-existing SC2086
findings in `release.yml`. That was an accepted compromise, recorded as a follow-up. This
change removes the compromise.

## Decisions

### 1. Quote `$GITHUB_ENV` (no behavior change)
`echo "ARTIFACT=$PKG.tar.gz" >> $GITHUB_ENV` becomes `... >> "$GITHUB_ENV"`. The environment
file path never contains whitespace, so the quote cannot change runtime behavior; it only
satisfies SC2086.

### 2. Shellcheck enabled by default, with an escape hatch
`validate-workflow.sh` now invokes `actionlint` with the shellcheck integration on. Since the
repository workflows are clean after decision 1, the default pre-flight passes. A
`--no-shellcheck` flag remains for the rare case where a finding is intentionally accepted.

### 3. Tests assert both directions
The test suite gains a fixture with a run step containing an unquoted expansion: it must fail
by default and pass with `--no-shellcheck`. The real repository is expected to pass with the
default (shellcheck on).

## Contracts

### `openspec/validate-workflow.sh`
- Usage: `source openspec/validate-workflow.sh [workflows-dir] [--require-actionlint] [--no-shellcheck]`
- Default: actionlint with shellcheck integration **enabled**.
- Exit: `0` = all checks pass; non-zero = first failing check.

## Follow-ups
(none)
