# Tasks

## 1. OpenSpec change
- [x] 1.1 Scaffold `openspec/changes/frontend-lint-followups/`.
- [x] 1.2 Write `proposal.md`, `design.md`, `tasks.md` and the spec delta
  (`specs/ci/quality-gates/spec.md`).
- [ ] 1.3 Get explicit user approval; then `touch openspec/changes/frontend-lint-followups/.approved`.

## 2. Read & baseline (pre-flight guard clears after approval)
- [x] 2.1 Read `frontend/src/pages/Settings.tsx` and `frontend/src/pages/OAuthCallback.tsx`;
  record the exact write-only state, the `eslint-disable`, and the `CRON_PRESETS` block.
- [x] 2.2 Baseline GREEN: `cd frontend && pnpm lint && npx tsc -b && pnpm test`.

## 3. Tests first (RED)
- [x] 3.1 Add/extend a test asserting the promoted rule: a non-component export from a
  component file fails lint (e.g. an ESLint unit check or a documented lint fixture).
- [x] 3.2 Confirm RED for the new behaviour while existing frontend tests stay green.

## 4. Implement (GREEN)
- [x] 4.1 `Settings.tsx`: remove write-only `retryPolicy`/`publishSettings` + 4 setters.
- [x] 4.2 `OAuthCallback.tsx`: lazy `useState` initializer; remove its `eslint-disable`.
- [x] 4.3 Move `CRON_PRESETS` to a constants module; update importers and tests.
- [x] 4.4 `frontend/eslint.config.js`: raise `react-refresh/only-export-components` to `error`.
- [x] 4.5 `pnpm lint` (0 errors, rule at error) + `npx tsc -b` + `pnpm test` all green.

## 5. Documentation & closure
- [x] 5.1 Update `docs/quality-gates.md` (rule at error; smell set resolved).
- [x] 5.2 REFACTOR pass; rerun lint + tsc + tests.
- [ ] 5.3 `openspec archive frontend-lint-followups --yes`; confirm the change dir is gone.
- [ ] 5.4 Create `plans/PLAN-006.md` (issue #100); PR `feature/frontend-lint-followups` ->
  `development`.

## 6. Acceptance criteria
- [x] 6.1 `pnpm lint` green with `react-refresh/only-export-components` at `error`.
- [x] 6.2 `npx tsc -b` and `pnpm test` green.
- [x] 6.3 No new `eslint-disable`; the `OAuthCallback.tsx` one is removed.
- [x] 6.4 No behavior change (existing tests untouched in intent).
