# Spec Delta

## Purpose
The local pre-flight for GitHub workflow changes (`openspec/validate-workflow.sh`) now runs
`actionlint` with the shellcheck integration enabled by default, and the repository's workflows
are shellcheck-clean.

## MODIFIED Requirements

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

## ADDED Requirements

### Requirement: Repository workflows pass shellcheck
The workflows in `.github/workflows/` SHALL be clean under actionlint's shellcheck integration,
so the default pre-flight passes without disabling it. In particular, the release workflow
SHALL quote shell variable expansions (for example `>> "$GITHUB_ENV"`).

#### Scenario: Release workflow is shellcheck-clean
- **WHEN** `actionlint` runs over `.github/workflows/` with the shellcheck integration enabled
- **THEN** it reports no findings and exits 0
- **AND** the release workflow writes to the environment file via `>> "$GITHUB_ENV"`
