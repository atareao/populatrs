# SDD guardrails: `require-proposal.sh` and `validate-workflow.sh`

Local pre-flight scripts that enforce the SDD (spec-driven) guardrails the project
`AGENTS.md` describes, plus a dependency-free test harness for them. They close the
inconsistency where `AGENTS.md` mandated two scripts that did not exist (issue #93).

## What it is

- **`openspec/require-proposal.sh`** — the SDD pre-flight guard. It blocks an agent from
  reading or writing protected source files unless there is an *active* change proposal in
  `openspec/changes/` carrying the `.approved` marker.
- **`openspec/validate-workflow.sh`** — the CI pre-flight. It lints the GitHub workflows with
  `actionlint` and asserts repository invariants established by issue #86.
- **`openspec/tests/`** — plain-bash tests for both scripts (`bats` is not installed, so no
  new dependency is introduced).

## Files involved

| File | Role |
|---|---|
| `openspec/require-proposal.sh` | SDD pre-flight guard (sourceable + executable). |
| `openspec/validate-workflow.sh` | Workflow lint + invariant assertions (sourceable + executable). |
| `openspec/tests/require-proposal.test.sh` | Tests for the guard. |
| `openspec/tests/validate-workflow.test.sh` | Tests for the workflow validator. |
| `openspec/tests/run.sh` | Runs every `*.test.sh` and prints a PASS/FAIL summary. |

## How it works

### `require-proposal.sh`

- **Protected paths:** `backend/src/**/*.rs` and `frontend/src/**/*.{ts,tsx}`.
- **Enforcement rule:**
  - invoked with **no arguments** -> enforced unconditionally (the blanket pre-flight used
    by `source openspec/require-proposal.sh`);
  - invoked **with path arguments** -> enforced only if at least one argument is a protected
    path (non-source arguments pass through untouched).
- **Active change:** a directory directly under `openspec/changes/` (excluding
  `openspec/changes/archive/`) containing a `proposal.md`.
- **Approved change:** an active change containing an empty `.approved` file.
- **Result when enforced:** no active change -> non-zero ("create one first"); active but
  none approved -> non-zero ("get explicit user approval"); at least one approved -> exit 0.
- It is safe to `source`: on failure it `return`s instead of `exit`ing, so the caller's shell
  survives, and the `source` command itself reports the non-zero status.
- Sets repo root from `OPENSPEC_REPO_ROOT` if set, else `git rev-parse --show-toplevel`.

### `validate-workflow.sh`

Runs three checks, exiting non-zero on the first failure:

1. **actionlint** over every `*.yml`/`*.yaml` in the workflows directory (default
   `.github/workflows`). `actionlint` only accepts files, so the directory is expanded first.
   The actionlint/shellcheck integration is **disabled by default** (`-shellcheck=`) because
   it flags pre-existing, info-level nits in embedded `run:` scripts that are unrelated to
   workflow correctness; pass `--shellcheck` to enable it. Missing `actionlint` is a warning
   unless `--require-actionlint` is given (use it in CI).
2. **No `secrets.GH_PAT`** (or any PAT secret) reference in any workflow file.
3. **`release-prepare.yml` permissions:** must declare both `contents: write` and
   `actions: write`.

It is likewise safe to `source`.

## How to run

```bash
# SDD guard, blanket pre-flight (fails if no approved active change):
source openspec/require-proposal.sh

# SDD guard, only when about to touch a specific protected file:
./openspec/require-proposal.sh backend/src/main.rs

# Workflow pre-flight (default .github/workflows):
./openspec/validate-workflow.sh
# ...enabling the shellcheck integration, or requiring actionlint in CI:
./openspec/validate-workflow.sh --shellcheck
./openspec/validate-workflow.sh --require-actionlint

# Tests (no dependencies beyond bash + actionlint for the lint case):
openspec/tests/run.sh
```

## Decisions

- **Create the scripts** (rather than relaxing `AGENTS.md`); `validate-workflow.sh` restores
  the local RED/GREEN for CI changes that `PLAN-003` left optional.
- **An active-but-unapproved change fails** (not a warning), matching the issue; this is
  stricter than the older wording in `docs/workflow-sdd-tdd.md`, which is now aligned.
- **Bash** (not POSIX sh); **plain-bash tests** because `bats` is not installed.
- **shellcheck integration opt-in** in the workflow validator (see above).

## Follow-ups

- Fix the pre-existing shellcheck nits in `.github/workflows/release.yml` (SC2086, unquoted
  `$GITHUB_ENV`) so `--shellcheck` can be enabled without noise.
- Decide whether to extend the guard to extra source extensions (e.g. `frontend/src/**/*.js`).
