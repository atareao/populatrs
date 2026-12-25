# Tasks

## 1. OpenSpec change
- [x] 1.1 Scaffold `openspec/changes/release-shellcheck-clean/`.
- [x] 1.2 Write `proposal.md`, `design.md`, `tasks.md` and the spec delta
  (`specs/ci/workflow-validation/spec.md`).
- [x] 1.3 Get explicit user approval; then `touch openspec/changes/release-shellcheck-clean/.approved`.

## 2. Tests first (RED)
- [x] 2.1 In `validate-workflow.test.sh`, add a fixture whose run step has an unquoted
  expansion (SC2086) and assert the default run FAILS.
- [x] 2.2 Add a case asserting `--no-shellcheck` makes that fixture PASS.
- [x] 2.3 Replace the old "shellcheck is opt-in" expectations.
- [x] 2.4 Run `openspec/tests/run.sh` -> confirm the new cases FAIL (default still disables
  shellcheck).

## 3. Implement (GREEN)
- [x] 3.1 `.github/workflows/release.yml`: quote `$GITHUB_ENV` in both branches (2 lines).
- [x] 3.2 `openspec/validate-workflow.sh`: enable shellcheck by default; add `--no-shellcheck`.
- [x] 3.3 Run `openspec/tests/run.sh` (green) and `actionlint` over `.github/workflows/`
  (shellcheck on) -> 0 findings.
- [x] 3.4 `shellcheck` over the scripts and tests; fix findings.

## 4. Documentation & consistency
- [x] 4.1 Update `docs/sdd-guardrails.md` (shellcheck now on by default; follow-up done).
- [x] 4.2 Create `plans/PLAN-005.md` referencing issue #96.

## 5. Closure
- [x] 5.1 REFACTOR pass; rerun suite + shellcheck.
- [x] 5.2 `openspec archive release-shellcheck-clean --yes`; confirm the change dir is gone.
- [x] 5.3 PR `feature/release-shellcheck-clean` -> `development`; tick and archive the plan.

## 6. Acceptance criteria
- [x] 6.1 `actionlint` with shellcheck enabled passes over `.github/workflows/`.
- [x] 6.2 `openspec/tests/run.sh` green.
- [x] 6.3 `docs/sdd-guardrails.md` reflects the flipped decision.
