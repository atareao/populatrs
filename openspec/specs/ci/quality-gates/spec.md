# ci/quality-gates Specification

## Purpose
Defines the quality gates every contribution must pass in CI: backend formatting, linting
and tests, plus frontend linting, type-checking and tests.

## Requirements

### Requirement: Backend strict lint gate
The backend SHALL pass `cargo clippy --all-targets -- -D warnings` and
`cargo fmt --all -- --check`, including test and example targets, with zero warnings and
zero errors.

#### Scenario: Clippy over all targets succeeds
- **WHEN** a developer runs `cargo clippy --all-targets -- -D warnings` in `backend/` on a clean checkout
- **THEN** the command exits with status 0 and prints no warnings

#### Scenario: Lint violation in a test target is caught
- **WHEN** a `#[cfg(test)]` module contains a lint violation such as a `match` expression equivalent to `matches!`
- **THEN** `cargo clippy --all-targets -- -D warnings` exits with a non-zero status

### Requirement: Frontend lint gate
The frontend SHALL provide an ESLint configuration and expose a `lint` package script, so that
`pnpm lint` (equivalently `npx eslint .`) lints the TypeScript and React sources and exits
successfully on a clean checkout. The configuration SHALL enforce
`react-refresh/only-export-components` at the `error` level.

#### Scenario: Lint script exists and passes
- **WHEN** a developer runs `pnpm lint` in `frontend/` on a clean checkout
- **THEN** the command exits with status 0 and reports no lint errors

#### Scenario: Lint script fails on a violation
- **WHEN** a source file contains a lint violation
- **THEN** `pnpm lint` exits with a non-zero status and reports the offending file

#### Scenario: Non-component export from a component file fails the gate
- **WHEN** a `.tsx` component file exports a non-component value that is not allowed by
  `allowConstantExport`
- **THEN** `pnpm lint` exits non-zero because `react-refresh/only-export-components` is `error`

### Requirement: Frontend type-check and test gates
The frontend SHALL pass `npx tsc -b` and the full Vitest suite (`pnpm test`) on a clean
checkout.

#### Scenario: Type-check and tests pass
- **WHEN** a developer runs `npx tsc -b` and then `pnpm test` in `frontend/`
- **THEN** both commands exit with status 0 and all tests pass

### Requirement: CI enforces all quality gates
The CI workflow SHALL run the backend gates and the frontend gates on every pull request
targeting `main` or `development`, installing frontend dependencies with pnpm and a frozen
lockfile.

#### Scenario: Pull request runs both stacks
- **WHEN** a pull request targets `main` or `development`
- **THEN** CI runs backend tests, backend format check and clippy with `--all-targets`, plus frontend lint, type-check and tests
- **AND** the workflow fails if any of those commands exits with a non-zero status

### Requirement: Frontend sources are free of the known lint smells
The frontend sources SHALL NOT contain the three lint smells left by PR #81: write-only React
state never read, an `eslint-disable` for `react-hooks/set-state-in-effect` that a lazy
`useState` initializer makes unnecessary, or a non-component constant exported from a
component file.

#### Scenario: No write-only state in Settings
- **WHEN** `frontend/src/pages/Settings.tsx` is inspected
- **THEN** it declares no state whose value is never read (no `retryPolicy`/`publishSettings`
  write-only state and no setters for it)

#### Scenario: OAuthCallback has no unnecessary disable
- **WHEN** `frontend/src/pages/OAuthCallback.tsx` is inspected
- **THEN** it has no `eslint-disable` for `react-hooks/set-state-in-effect`
- **AND** `pnpm lint` reports no violation for it

#### Scenario: CRON_PRESETS lives outside a component file
- **WHEN** the frontend module that exports `CRON_PRESETS` is inspected
- **THEN** it is not a `.tsx` component file
- **AND** consumers import it from that module
