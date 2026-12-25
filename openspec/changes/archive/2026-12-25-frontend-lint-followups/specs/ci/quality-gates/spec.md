# Spec Delta

## Purpose
The frontend lint gate enforces `react-refresh/only-export-components` at `error` and the
frontend sources are free of the three lint smells left by PR #81.

## MODIFIED Requirements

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

## ADDED Requirements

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
