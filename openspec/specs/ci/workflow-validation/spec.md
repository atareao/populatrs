# ci/workflow-validation Specification

## Purpose
Defines the local pre-flight for GitHub workflow changes: lint the workflows with
`actionlint` and assert the repository-specific invariants established by issue #86, so that
workflow edits can be verified RED/GREEN locally instead of only on the remote.

## Requirements

### Requirement: Lint workflows with actionlint
`openspec/validate-workflow.sh` SHALL run `actionlint` against every workflow file in the
workflows directory (default `.github/workflows`) with the actionlint/shellcheck integration
enabled by default, and exit non-zero if actionlint reports any problem. It SHALL provide a
`--no-shellcheck` flag that disables the integration.

#### Scenario: Clean workflows pass
- **WHEN** every workflow file is valid and `actionlint` is available
- **THEN** the script runs `actionlint` successfully and exits 0

#### Scenario: Invalid workflow fails
- **WHEN** a workflow contains a syntax or semantic error detectable by `actionlint`
- **THEN** the script exits non-zero and surfaces actionlint's output

#### Scenario: Shellcheck integration is opt-in
- **WHEN** the script is invoked with `--no-shellcheck`
- **THEN** actionlint runs with the shellcheck integration disabled
- **AND** embedded `run:` script findings do not fail the check

#### Scenario: Shellcheck findings fail the check
- **WHEN** a workflow run step contains an unquoted variable expansion flagged by shellcheck
- **THEN** the script exits non-zero and surfaces the finding

### Requirement: Assert no personal access token secret
`openspec/validate-workflow.sh` SHALL assert that `secrets.GH_PAT` does not appear in any file
under the workflows directory, exiting non-zero if it does.

#### Scenario: GH_PAT absent
- **WHEN** no workflow references `secrets.GH_PAT`
- **THEN** the assertion passes and the script continues

#### Scenario: GH_PAT present
- **WHEN** a workflow references `secrets.GH_PAT`
- **THEN** the script exits non-zero and names the offending file

### Requirement: Assert release workflow permissions
`openspec/validate-workflow.sh` SHALL assert that `release-prepare.yml` declares both
`contents: write` and `actions: write` in its `permissions:` block, exiting non-zero if
either is missing.

#### Scenario: Required scopes declared
- **WHEN** `release-prepare.yml` declares `contents: write` and `actions: write`
- **THEN** the assertion passes

#### Scenario: Missing scope
- **WHEN** `release-prepare.yml` omits `actions: write`
- **THEN** the script exits non-zero and reports the missing scope

### Requirement: Script is safe to source and to execute
`openspec/validate-workflow.sh` SHALL be usable both as `source openspec/validate-workflow.sh`
and as a directly executed script, without terminating the caller's shell when sourced.

#### Scenario: Sourced usage does not exit the shell
- **WHEN** the script is sourced by a shell and a check fails
- **THEN** the shell keeps running
- **AND** the `source` command reports a non-zero status

### Requirement: Repository workflows pass shellcheck
The workflows in `.github/workflows/` SHALL be clean under actionlint's shellcheck integration,
so the default pre-flight passes without disabling it. In particular, the release workflow
SHALL quote shell variable expansions (for example `>> "$GITHUB_ENV"`).

#### Scenario: Release workflow is shellcheck-clean
- **WHEN** `actionlint` runs over `.github/workflows/` with the shellcheck integration enabled
- **THEN** it reports no findings and exits 0
- **AND** the release workflow writes to the environment file via `>> "$GITHUB_ENV"`
