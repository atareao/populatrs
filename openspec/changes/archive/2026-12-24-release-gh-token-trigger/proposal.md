# Proposal

## Why
The `release-prepare.yml` workflow fails on every push to `main` at the *Trigger Release
workflow* step with `HTTP 401: Bad credentials`, because it authenticates the `gh` CLI and
the subsequent git push with `secrets.GH_PAT`, which is invalid. The release chain is
therefore broken: the *Sync development with main* step is skipped in cascade and releases
stop being published for new commits.

## What Changes
- Stop depending on the `GH_PAT` secret: authenticate both the *Trigger Release workflow*
  and the *Sync development with main* steps with the built-in `${{ github.token }}`.
- Add `actions: write` to the workflow-level `permissions:` block so the built-in token can
  dispatch the `Release` workflow via `workflow_dispatch`.
- Keep `contents: write` (needed to push the release commit, the tag and the sync branch).
- Document the accepted side effect: a commit pushed with `github.token` does not trigger
  other workflows, so the `development` sync will not run `ci.yml`.
- Remove the now-unused `GH_PAT` secret after the fix is verified.

## Capabilities

### New Capabilities
- `ci/release-automation`: the contract of the automated release pipeline — on a push to
  `main`, the release-preparation workflow SHALL authenticate with the built-in
  `github.token` (no personal access token), dispatch the `Release` workflow for the new
  `v<VERSION>` tag, and sync `development` with `main`.

### Modified Capabilities
(none)

## Impact
- `.github/workflows/release-prepare.yml` — the only code change.
- No source code, API contract, database or runtime behavior change.
- Operational: the `GH_PAT` secret is deleted once the fix is confirmed on `main`.