# Design

## Context
`AGENTS.md` (section I) and `docs/workflow-sdd-tdd.md` describe two pre-flight scripts that
must exist for the SDD guardrails to be real. Issue #93 asks for them, and explicitly leaves
open the choice between *creating* the scripts and *relaxing* `AGENTS.md`. This design records
the decision and the concrete contracts.

## Decisions

### 1. Create the scripts (do not relax AGENTS.md)
The scripts are cheap and `validate-workflow.sh` restores the local RED/GREEN for CI changes
that `PLAN-003` left unimplemented. `AGENTS.md` stays as-is and becomes truthful.

### 2. `require-proposal.sh` semantics
- A change proposal is **active** when a directory exists under `openspec/changes/`
  (excluding `openspec/changes/archive/`) containing a `proposal.md` file.
- A change proposal is **approved** when it contains an empty `.approved` marker file.
- The guard is **enforced** when:
  - it is invoked with one or more path arguments and at least one matches a protected
    glob (`backend/src/**/*.rs`, `frontend/src/**/*.{ts,tsx}`), or
  - it is invoked with **no** arguments (conservative blanket pre-flight, matching the
    documented `source openspec/require-proposal.sh` usage).
- When enforced: no active change -> non-zero with a message pointing to
  `openspec new change <feature>`; active but none approved -> non-zero asking for explicit
  approval; at least one approved active change -> exit 0.
- When not enforced (non-source arguments only): exit 0.

### 3. Unapproved active change FAILS (not warns)
The issue requires failing when there is no approved change. This is stricter than the
current `docs/workflow-sdd-tdd.md` wording ("shows a warning"). The doc will be aligned to
"fails" so tooling and documentation agree.

### 4. Sourceable AND executable
Both scripts detect how they were invoked (`${BASH_SOURCE[0]}` vs `$0`) and use `return`
when sourced and `exit` when executed, so a failing guard never terminates the caller's
interactive shell.

### 5. Bash, not POSIX sh
Arrays and `[[ ]]` keep path matching readable; bash is available in the dev and CI
environment. Shebang `#!/usr/bin/env bash` plus `set -euo pipefail`.

### 6. `validate-workflow.sh` scope
Checks, in order, and exits non-zero on the first failure:
1. `actionlint` over every workflow file in the directory (default `.github/workflows/`).
   `actionlint` only accepts files, so the directory is expanded to `*.yml`/`*.yaml` first.
   Skipped with a warning only if `actionlint` is absent; `--require-actionlint` makes its
   absence fatal (for CI).
2. No `secrets.GH_PAT` reference in any file under the directory.
3. `release-prepare.yml` declares both `contents: write` and `actions: write` in its
   `permissions:` block.

**Shellcheck integration disabled by default.** actionlint bundles shellcheck and flags
pre-existing, info-level nits inside `run:` scripts (e.g. `release.yml` unquoted
`$GITHUB_ENV`, SC2086) that are unrelated to workflow correctness and out of scope for this
change. actionlint is therefore invoked as `actionlint -shellcheck=` by default; pass
`--shellcheck` to enable the integration and fail on those findings. Fixing the pre-existing
`release.yml` nits is recorded as a follow-up, not done here.

### 7. Test harness: plain bash, no `bats`
`bats` is not installed in the toolchain (verified). Tests are plain bash scripts under
`openspec/tests/` run by `openspec/tests/run.sh`, so no new dependency is introduced.

## Contracts

### `openspec/require-proposal.sh`
- Usage: `source openspec/require-proposal.sh [path ...]` or `./openspec/require-proposal.sh [path ...]`
- Protected globs: `backend/src/**/*.rs`, `frontend/src/**/*.{ts,tsx}`.
- Exit: `0` = allowed; non-zero = blocked. Prints the reason on stderr.

### `openspec/validate-workflow.sh`
- Usage: `source openspec/validate-workflow.sh [workflows-dir] [--require-actionlint] [--shellcheck]`
- Default dir: `.github/workflows`. `--shellcheck` enables the actionlint/shellcheck integration.
- Exit: `0` = all checks pass; non-zero = first failing check, reason on stderr.

### `openspec/tests/run.sh`
- Runs every `openspec/tests/*.test.sh`; exit 0 only if all pass. Prints a PASS/FAIL summary.

## Follow-ups
- Fix the pre-existing shellcheck nits in `.github/workflows/release.yml` (unquoted
  `$GITHUB_ENV`, SC2086) so the integration could be enabled without noise.
- Decide whether to cover extra source extensions (e.g. `frontend/src/**/*.js`). Deferred;
  `AGENTS.md` names only `.rs` and `.{tsx,ts}`.
