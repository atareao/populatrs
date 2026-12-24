# ci/release-automation Specification

## Purpose
Defines the automated release pipeline for the repository: every push to `main` prepares a
release (version bump, changelog, commit, tag), dispatches the `Release` workflow for the new
tag, and syncs `development` with `main`, authenticating exclusively with the built-in
workflow token (no personal access token).

## Requirements

### Requirement: Release preparation authenticates with the built-in token
The `release-prepare.yml` workflow SHALL authenticate its `gh` CLI and git operations with
`${{ github.token }}` and SHALL NOT depend on any personal access token secret such as
`GH_PAT`.

#### Scenario: No PAT reference remains
- **WHEN** the workflow files are inspected
- **THEN** `secrets.GH_PAT` (or any PAT secret) does not appear in `.github/workflows/release-prepare.yml`
- **AND** the `GH_TOKEN` env of every release step is set to `${{ github.token }}`

#### Scenario: Push to main no longer fails with a bad-credentials 401
- **WHEN** a commit is pushed to `main` and `release-prepare.yml` runs
- **THEN** no step fails with `HTTP 401: Bad credentials`

### Requirement: Workflow declares the permissions it needs
The `release-prepare.yml` workflow SHALL declare a workflow-level `permissions:` block
granting `contents: write` (to push the release commit, tag and sync branch) and
`actions: write` (to dispatch the `Release` workflow).

#### Scenario: Required scopes are present
- **WHEN** the `permissions:` block of `release-prepare.yml` is inspected
- **THEN** it grants both `contents: write` and `actions: write`

### Requirement: Release workflow is dispatched for the new tag
After committing and tagging the release, the workflow SHALL dispatch the `Release` workflow
on the newly created `v<VERSION>` tag.

#### Scenario: Dispatch succeeds
- **WHEN** the prepare job reaches the *Trigger Release workflow* step
- **THEN** the step exits successfully
- **AND** a `Release` workflow run is created for the `v<VERSION>` ref

### Requirement: Development is synced with main
After the release commit, the workflow SHALL merge `main` into `development` and push the
result, so `development` never lags behind a release.

#### Scenario: Sync step runs and pushes
- **WHEN** the *Sync development with main* step executes
- **THEN** it exits successfully and `origin/development` contains the release commit from `main`

#### Scenario: Sync commit does not retrigger CI
- **WHEN** the sync is pushed to `development` using the built-in token
- **THEN** `ci.yml` is not automatically triggered by that push (accepted, documented behavior)

### Requirement: Full run ends green
A push to `main` SHALL result in every step of `release-prepare.yml` concluding `success`,
including *Trigger Release workflow* and *Sync development with main*.

#### Scenario: End-to-end verification on the remote
- **WHEN** the release-preparation run for a push to `main` is inspected with `gh run view <id> --json jobs`
- **THEN** all steps report `conclusion: success`
