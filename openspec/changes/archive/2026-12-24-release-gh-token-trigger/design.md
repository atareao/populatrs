# Design

## Context
- `.github/workflows/release-prepare.yml` runs on `push` to `main` (and `workflow_dispatch`).
  It bumps the version with vampus, generates the changelog, commits/tags/pushes, then
  dispatches `Release` and syncs `development`.
- The *Trigger Release workflow* (lines 63-68) and *Sync development with main* (lines 69-78)
  both set `GH_TOKEN: ${{ secrets.GH_PAT }}`. The secret exists but is invalid, producing
  `HTTP 401: Bad credentials`; the run fails and the sync step is skipped in cascade.
- The repository sets `default_workflow_permissions: "read"`, but `release.yml` already
  elevates with a `permissions: contents: write, packages: write` block and works using
  `github.token` — so at workflow level the `permissions:` block elevates above the default.
- Red baseline observed on `main`: runs `42975025287`, `42974480207`, `42968256546`.
- `workflow_dispatch` is the documented exception to "events triggered by `GITHUB_TOKEN` do
  not create runs" (GitHub changelog 2022-09-08; "Triggering a workflow from a workflow"),
  so `github.token` can dispatch `Release` provided it has the `actions: write` scope.

## Goals / Non-Goals

**Goals:**
- Make `release-prepare.yml` succeed end to end without any personal access token.
- Keep the least-privilege built-in `github.token`.
- Preserve the existing release behavior (version bump, changelog, tag, `Release` dispatch,
  `development` sync).

**Non-Goals:**
- Fixing the unrelated `backend/Cargo.lock` version drift (0.4.23 vs 0.4.25).
- Changing how `release.yml` builds or publishes artifacts.
- Rewriting the release model (e.g. moving to tag-push-triggered releases).

## Decisions

1. **Use `${{ github.token }}` instead of `secrets.GH_PAT` in both steps.**
   Rationale: the token is automatically scoped to the repository, rotates with the job and
   needs no manual management. Alternative considered: regenerating the PAT — rejected by the
   user (extra secret lifecycle, expiry and rotation burden).

2. **Add `actions: write` to the workflow-level `permissions:` block (keeping `contents: write`).**
   Rationale: dispatching a workflow via `gh workflow run` requires the `actions: write`
   scope; without it the *Trigger Release workflow* step would fail with a permission error
   even once the 401 is gone.

3. **Keep `contents: write`** for pushing the release commit, the tag and the sync branch
   (already present today).

4. **Accept and document the no-retrigger side effect.** Commits pushed with `github.token`
   do not trigger other workflows, so the `development` sync commit will not run `ci.yml`.
   Mitigation: the sync is a merge of an already-tested `main`; the resulting `development`
   head can be verified manually if required.

5. **Remove the `GH_PAT` secret** after the fix is verified on `main`.

## Risks / Trade-offs
- **Sync commit does not trigger CI on `development`** — documented, accepted side effect;
  mitigated because `main` was already green.
- **`actions: write` broadens the token** beyond `contents: write`. Scope is limited to this
  workflow and to dispatching workflows; accepted.
- **GREEN is only verifiable remotely** (it requires a real push to `main`), so the
  authoritative check is the next `release-prepare.yml` run on `main`, not a local command.