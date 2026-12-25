# Design

## Context
Three lint follow-ups from PR #81. All are behavior-preserving cleanups plus one rule
promotion. This change closes them together because they share the same quality gate.

## Decisions

### 1. Remove write-only state, do not persist it
`retryPolicy` and `publishSettings` in `Settings.tsx` (and their four setters) are never read.
They are removed outright rather than wired up: nothing consumes them today, and inventing a
consumer would be a feature, not a cleanup.

### 2. Lazy `useState` initializer in `OAuthCallback.tsx`
The state that triggered `react-hooks/set-state-in-effect` is initialized from a value that is
already available at mount time; moving it into the `useState(() => ...)` initializer removes
the effect-time set and lets the `eslint-disable` go away. Exact expression confirmed while
implementing (the file is read after approval, per the SDD pre-flight).

### 3. `CRON_PRESETS` moves to a constants module
A non-component export from a component file is what keeps
`react-refresh/only-export-components` at `warn`. Moving the constant to
`frontend/src/utils/constants.ts` (or `frontend/src/constants/`) lets the rule be `error`.
Exact module path chosen at implementation time to match existing conventions.

### 4. Promote the rule to `error`
Once no component file exports non-component values, `react-refresh/only-export-components` is
raised to `error` so the smell cannot return. `allowConstantExport` stays as configured.

## Contracts
- `frontend/eslint.config.js`: `'react-refresh/only-export-components': ['error', { allowConstantExport: true }]`.
- `CRON_PRESETS` keeps its value/shape; only its module location changes.
- Public component props/behavior of `Settings.tsx` and `OAuthCallback.tsx` are unchanged.

## Follow-ups
- The five intentional `eslint-disable-next-line react-hooks/set-state-in-effect` loaders from
  PR #81 remain: only the `OAuthCallback.tsx` one is removed here.
