# Proposal

## Why
Follow-up declared by the `openspec-guardrails` change (issue #93). `openspec/validate-workflow.sh`
runs `actionlint` with its shellcheck integration **disabled by default** because
`.github/workflows/release.yml` carries two pre-existing **SC2086** findings (unquoted
`$GITHUB_ENV` in the *Prepare archive* step). This weakens the local guardrail: bugs inside
`run:` scripts are not caught by the default pre-flight.

## What Changes
- Fix the two SC2086 findings in `.github/workflows/release.yml` by quoting the variable
  (`>> "$GITHUB_ENV"`); this is a no-op at runtime.
- Flip `openspec/validate-workflow.sh` to run `actionlint` with the shellcheck integration
  **enabled by default**, adding a `--no-shellcheck` escape hatch.
- Update `openspec/tests/validate-workflow.test.sh` and `docs/sdd-guardrails.md` accordingly.

## Capabilities

### Modified Capabilities
- `ci/workflow-validation`: the actionlint shellcheck integration becomes enabled by default
  (it was opt-in), and a new requirement states that the repository's workflows must be clean
  under it.

### New Capabilities
(none)

## Impact
- `.github/workflows/release.yml` (2 lines, non-functional quoting fix).
- `openspec/validate-workflow.sh`, `openspec/tests/validate-workflow.test.sh`,
  `docs/sdd-guardrails.md`.
- No behavior change to the release pipeline; the CI pre-flight guardrail gets stricter.
