# Tasks

## 1. OpenSpec change
- [x] 1.1 Scaffold `openspec/changes/openspec-guardrails/` (`.openspec.yaml`).
- [x] 1.2 Write `proposal.md`, `design.md`, `tasks.md` and the two spec deltas
  (`specs/tooling/sdd-guardrails/spec.md`, `specs/ci/workflow-validation/spec.md`).
- [x] 1.3 Get explicit user approval; then
  `touch openspec/changes/openspec-guardrails/.approved`.

## 2. Tests first (RED)
- [x] 2.1 Write `openspec/tests/require-proposal.test.sh`: no-arg enforcement; protected path
  argument; non-source argument; no active change; active-but-unapproved; approved active
  change; sourced usage does not kill the shell; direct execution status.
- [x] 2.2 Write `openspec/tests/validate-workflow.test.sh`: actionlint pass; dirty workflow
  fails; `secrets.GH_PAT` absent/present; permissions present/missing; sourced usage.
- [x] 2.3 Add `openspec/tests/run.sh` runner (runs every `*.test.sh`, PASS/FAIL summary).
- [x] 2.4 Run `openspec/tests/run.sh` -> confirm the new tests FAIL (scripts do not exist
  yet) while nothing else regresses.

## 3. Implement (GREEN)
- [x] 3.1 Implement `openspec/require-proposal.sh` (bash, sourceable + executable; protected
  globs `backend/src/**/*.rs`, `frontend/src/**/*.{ts,tsx}`; `.approved` gate).
- [x] 3.2 Implement `openspec/validate-workflow.sh` (bash; actionlint + no `secrets.GH_PAT`
  + `release-prepare.yml` declares `contents: write` and `actions: write`; sourceable +
  executable).
- [x] 3.3 `chmod +x` both scripts; run `openspec/tests/run.sh` -> all tests pass.
- [x] 3.4 Run `shellcheck` on the two scripts and the tests; fix all findings.

## 4. Documentation & consistency
- [x] 4.1 Write `docs/sdd-guardrails.md` (what it is, files involved, how it works, how to
  run each script, decisions, follow-ups).
- [x] 4.2 Align `docs/workflow-sdd-tdd.md` (and check `AGENTS.md`) wording with the
  implemented "unapproved change fails" semantics.
- [x] 4.3 Create `plans/PLAN-004.md` referencing issue #93.

## 5. Closure
- [x] 5.1 REFACTOR pass; rerun `openspec/tests/run.sh` + `shellcheck`.
- [x] 5.2 `openspec archive openspec-guardrails --yes`; confirm
  `openspec/changes/openspec-guardrails/` is gone (manual `rm -rf` if not).
- [x] 5.3 Open PR `feature/openspec-guardrails` -> `development`; tick and archive the plan.

## 6. Acceptance criteria
- [x] 6.1 `openspec/require-proposal.sh` and `openspec/validate-workflow.sh` exist, with
  tests green.
- [x] 6.2 Both are documented in `docs/sdd-guardrails.md`.
- [x] 6.3 `AGENTS.md` and the repo are consistent (the documented pre-flight exists).
