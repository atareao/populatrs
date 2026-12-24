# Tasks

## 1. OpenSpec change
- [x] 1.1 Scaffold `openspec/changes/release-gh-token-trigger/` (`.openspec.yaml`).
- [ ] 1.2 Write `proposal.md`, `design.md`, `tasks.md` and `specs/ci/release-automation/spec.md`.
- [ ] 1.3 Get explicit user approval; then `touch openspec/changes/release-gh-token-trigger/.approved`.

## 2. Apply the workflow fix
- [ ] 2.1 RED baseline recorded: run `42975025287` on `main` fails at *Trigger Release workflow* with `HTTP 401: Bad credentials`; the sync step is `skipped`.
- [ ] 2.2 In `.github/workflows/release-prepare.yml`, add `actions: write` to the workflow `permissions:` block, keeping `contents: write`.
- [ ] 2.3 Replace `GH_TOKEN: ${{ secrets.GH_PAT }}` with `${{ github.token }}` in the *Trigger Release workflow* step.
- [ ] 2.4 Replace `GH_TOKEN: ${{ secrets.GH_PAT }}` with `${{ github.token }}` in the *Sync development with main* step.
- [ ] 2.5 Assert `rg -n 'GH_PAT' .github/workflows/` returns nothing.
- [ ] 2.6 Validate the YAML with `actionlint .github/workflows/release-prepare.yml`.

## 3. Verification (RED -> GREEN)
- [ ] 3.1 (Optional, decided) Add `openspec/validate-workflow.sh` (actionlint + assert no `secrets.GH_PAT` + assert `contents: write` and `actions: write`) to get a local RED/GREEN, and wire it as the pre-flight.
- [ ] 3.2 GREEN (authoritative, remote only): push to `main`, then `gh run view <id> --json jobs --jq '.jobs[].steps[] | "\(.conclusion) \(.name)"'` shows all steps `success`, including *Trigger Release workflow* and *Sync development with main*.
- [ ] 3.3 Confirm `release.yml` (workflow `Release`) triggered on tag `v<VERSION>`.

## 4. Closure
- [ ] 4.1 Write `docs/release-automation.md` (what it is, files, how it works, the token decision, the accepted sync-does-not-trigger-CI side effect, GH_PAT removal).
- [ ] 4.2 Remove the now-unused `GH_PAT` secret (`gh secret delete GH_PAT`).
- [ ] 4.3 Archive: `openspec archive release-gh-token-trigger --yes`, then confirm `openspec/changes/release-gh-token-trigger/` is gone.
- [ ] 4.4 Merge the hotfix to `main` via PR and sync `development`; tick and archive `plans/PLAN-003.md`.

## 5. Acceptance criteria
- [ ] 5.1 No `secrets.GH_PAT` reference remains in any workflow.
- [ ] 5.2 The next `release-prepare.yml` run on `main` fully green.
- [ ] 5.3 The `Release` workflow is dispatched for the new tag.
- [ ] 5.4 `development` contains the release commit.