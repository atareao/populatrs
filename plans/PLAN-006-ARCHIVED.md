# PLAN-006 — Follow-ups de lint del frontend (PR #81)

- **Issue:** #100 (🧹 chore(frontend): resuelve follow-ups de lint — Settings, OAuthCallback, CRON_PRESETS)
- **Rama:** `feature/frontend-lint-followups` (desde `development`) → PR a `development`
- **Change OpenSpec:** `openspec/changes/frontend-lint-followups/` (archivado: `2026-12-25-frontend-lint-followups`)
- **Estado:** Cerrado (PR #101 fusionado en `development`)

## Objetivo

Cerrar los tres follow-ups de lint no bloqueantes que dejó el PR #81 al adoptar ESLint 9, **sin cambiar comportamiento**, y endurecer la puerta de calidad elevando `react-refresh/only-export-components` de `warn` a `error`.

## Baseline (antes)

- `pnpm lint`: 1 warning (`Settings.tsx:42`, `CRON_PRESETS` exportado junto al componente).
- `npx tsc -b`: rc=0. `pnpm test`: 165/165.

## Alcance

- `frontend/src/pages/Settings.tsx`: eliminar el estado write-only `retryPolicy`/`publishSettings` y sus 4 setters.
- `frontend/src/pages/OAuthCallback.tsx`: inicializador perezoso en `useState`; retirar el `eslint-disable` de `react-hooks/set-state-in-effect`.
- `CRON_PRESETS` movido a `frontend/src/utils/constants.ts` (valores idénticos) e importadores/tests actualizados.
- `frontend/eslint.config.js`: `react-refresh/only-export-components` de `warn` a `error`.
- `docs/quality-gates.md`.

## No-objetivos

- No cambia comportamiento de UI ni de datos.
- No se tocan los otros 4 `eslint-disable` de loaders fetch-on-mount (FeedList, LogsPage, PublisherList, useAuth): resolverlos exigiría una librería de data-fetching, fuera de alcance.

## Decisiones

1. El estado write-only se **elimina** (no se inventa un consumidor): nada lo lee hoy.
2. `OAuthCallback.tsx` usa inicializador perezoso para resolver la rama de parámetros ausentes en mount, sin `setState` en efecto.
3. `CRON_PRESETS` vive en `frontend/src/utils/constants.ts` (módulo sin JSX), lo que permite `allowConstantExport` con la regla en `error`.

## Tareas

- [x] 1.1 Scaffold del change `frontend-lint-followups`.
- [x] 1.2 proposal.md + design.md + tasks.md + spec delta (`ci/quality-gates`).
- [x] 1.3 Aprobación explícita + `.approved`.
- [x] 2. Baseline: lint (1 warning), tsc, test.
- [x] 3. RED: regla a `error` → lint falla (1 error en `Settings.tsx:42`).
- [x] 4. GREEN: movido `CRON_PRESETS`; estado write-only eliminado; `OAuthCallback` perezoso; lint 0/0, tsc rc=0, test 165/165.
- [x] 5.1 Auditoría `@react-reviewer`: APRUEBA.
- [x] 5.2 `docs/quality-gates.md` actualizada; change archivado.
- [x] 5.3 PR #101 a `development` fusionado; plan archivado.

## Criterios de aceptación

- [x] `pnpm lint` verde con `react-refresh/only-export-components` en `error`.
- [x] `npx tsc -b` y `pnpm test` verdes (165/165).
- [x] Sin `eslint-disable` nuevo; retirado el de `OAuthCallback.tsx`.
- [x] Comportamiento sin cambios (tests existentes intactos).