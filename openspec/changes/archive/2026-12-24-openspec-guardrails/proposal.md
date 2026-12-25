# Proposal

## Why
`AGENTS.md` (section I) declares a mandatory pre-flight for this repository:
`source openspec/require-proposal.sh` before any read or write of `backend/src/*.rs` or
`frontend/src/*.{tsx,ts}`, and `source openspec/validate-workflow.sh` to validate the CI
workflows. Neither script exists in the repository, so the rule is a dead letter and the
workflow it is meant to protect is unenforced. On top of that, workflow changes (like the
release-token fix of issue #86) can today only be verified on the remote; a local
`validate-workflow.sh` closes that RED/GREEN gap that `PLAN-003` left optional.

## What Changes
- Add `openspec/require-proposal.sh`: a sourceable, directly runnable guard that fails
  (exit != 0 with a clear message) when protected source paths are touched without an
  active change proposal in `openspec/changes/` carrying the `.approved` marker.
- Add `openspec/validate-workflow.sh`: runs `actionlint` over `.github/workflows/`, asserts
  no `secrets.GH_PAT` reference remains, and asserts `release-prepare.yml` declares
  `contents: write` and `actions: write` in its `permissions:` block.
- Add a dependency-free shell test harness for both scripts (`openspec/tests/`).
- Document both scripts in `docs/sdd-guardrails.md`.
- Keep `AGENTS.md` and the repo consistent: the documented pre-flight now exists.

## Decision
Create the scripts (they are cheap, and `validate-workflow.sh` provides the local RED/GREEN
that `PLAN-003` explicitly deferred) instead of relaxing the requirement in `AGENTS.md`.

## Capabilities

### New Capabilities
- `tooling/sdd-guardrails`: the pre-flight guard that enforces Phase 1 (SDD) before any
  protected source file is read or written.
- `ci/workflow-validation`: the local pre-flight that lints the GitHub workflows and
  asserts the repository-specific invariants that issue #86 established.

### Modified Capabilities
(none)

## Impact
- New files only: `openspec/require-proposal.sh`, `openspec/validate-workflow.sh`,
  `openspec/tests/*`, `docs/sdd-guardrails.md`, `plans/PLAN-004.md`.
- No application source, API contract, database or runtime behavior change.
- Operational: `AGENTS.md`'s pre-flight becomes effective once the scripts land.
