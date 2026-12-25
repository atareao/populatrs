# Proposal

## Why
PR #81 introduced ESLint 9 (flat config) to the frontend and left three non-blocking lint
follow-ups, flagged by the `@react-reviewer` audit. They are technical debt that weakens the
frontend quality gate:
1. `frontend/src/pages/Settings.tsx` holds write-only state (`retryPolicy`, `publishSettings`)
   whose four setters are never read — dead state that misleads readers.
2. `frontend/src/pages/OAuthCallback.tsx` needs a lazy `useState` initializer to drop its
   `eslint-disable` for `react-hooks/set-state-in-effect`.
3. `CRON_PRESETS` lives in `Settings.tsx`; exporting a non-component constant from a component
   file forces `react-refresh/only-export-components` to stay at `warn`.

## What Changes
- Remove the write-only state and its setters from `Settings.tsx` (behavior preserved).
- Lazily initialize state in `OAuthCallback.tsx` and remove its `eslint-disable`.
- Move `CRON_PRESETS` to a dedicated constants module and update importers.
- Raise `react-refresh/only-export-components` from `warn` to `error` in
  `frontend/eslint.config.js`.

## Capabilities

### Modified Capabilities
- `ci/quality-gates`: the frontend lint gate now enforces
  `react-refresh/only-export-components` at `error`, and the frontend sources are free of the
  three known lint smells.

### New Capabilities
(none)

## Impact
- `frontend/src/pages/Settings.tsx`, `frontend/src/pages/OAuthCallback.tsx`, a new constants
  module, `frontend/eslint.config.js`.
- No behavior change; the existing Vitest suite and `tsc -b` must stay green.
