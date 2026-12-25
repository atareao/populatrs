# HANDOFF

## Estado (2026-12-25)

**Issues #93 y #96 RESUELTOS y promovidos a `main` (release v0.4.28). Issue #100 (follow-ups de lint del frontend) RESUELTO (PR #101, `development`). Sin change activo.**

### Issue #93 — guardarraíles SDD — HECHO (pendiente de merge)
- `openspec/require-proposal.sh`: pre-flight SDD. Bloquea (exit != 0) leer/escribir
  `backend/src/**/*.rs` y `frontend/src/**/*.{ts,tsx}` sin change activo con `.approved`.
  Sourceable y ejecutable.
- `openspec/validate-workflow.sh`: `actionlint` (shellcheck desactivado por defecto;
  `--shellcheck` lo activa) + assert sin `secrets.GH_PAT` + assert `release-prepare.yml`
  con `contents: write` y `actions: write`.
- Tests bash sin dependencias en `openspec/tests/` (17/17 verde); `shellcheck` limpio.
- Change `openspec-guardrails` (SDD) aprobado y **archivado**
  (`openspec/changes/archive/2026-12-24-openspec-guardrails/`); deltas fusionados en
  `openspec/specs/tooling/sdd-guardrails/` y `openspec/specs/ci/workflow-validation/`.
- `docs/sdd-guardrails.md` + alineación de `AGENTS.md` y `docs/workflow-sdd-tdd.md`
  (change activo sin `.approved` ahora **falla**, no avisa).
- `plans/PLAN-004.md` creado.

### Issue #96 — release.yml limpio bajo shellcheck (follow-up #93) — HECHO
- `.github/workflows/release.yml`: cita `$GITHUB_ENV` (2 SC2086; no funcional).
- `openspec/validate-workflow.sh`: integración shellcheck **ON por defecto**; `--no-shellcheck`.
- Spec `ci/workflow-validation` actualizada (MODIFIED + ADDED); change archivado.
- `docs/sdd-guardrails.md` y `plans/PLAN-005-ARCHIVED.md`. PR #97 fusionado (`6e4d5c6`).

### Issue #100 — follow-ups de lint del frontend (PR #81) — HECHO
- `Settings.tsx`: eliminado el estado write-only `retryPolicy`/`publishSettings` y sus 4 setters.
- `OAuthCallback.tsx`: inicializador perezoso en `useState`; retirado el `eslint-disable` de
  `react-hooks/set-state-in-effect`.
- `CRON_PRESETS` movido a `frontend/src/utils/constants.ts`; `react-refresh/only-export-components`
  de `warn` a **`error`**. Spec `ci/quality-gates` actualizada (MODIFIED + ADDED).
- `docs/quality-gates.md` y `plans/PLAN-006-ARCHIVED.md`. PR #101 fusionado (`9406bb2`);
  auditoría `@react-reviewer`: APRUEBA. Gates: lint 0/0, tsc rc=0, test 165/165.

### Nota de cierre
- #93 y #96 cerrados tras promover `development` → `main` (release **v0.4.28**, PR #99).
- Issue **#100 sigue OPEN**: se cerrará al promover `development` → `main` en el próximo release.
- Ramas merged (`feature/*`, `chore/*`) pueden borrarse.

### ⚠️ Estado del repo (cosas que NO se deben perder)
- Siguen **dos `git stash` PENDIENTES** (no borrar):
  - `stash@{0}: handoff-pre-closure-86`.
  - `stash@{1}: wip: backend/Cargo.lock 0.4.23->0.4.25 (ajeno, lock desincronizado)`.

## Tareas pendientes (próximas sesiones)
1. **Hygiene:** conviven `plans/PLAN-001.md` y `plans/PLAN-001-ARCHIVED.md` (duplicado obsoleto).
2. **`backend/Cargo.lock` desincronizado** respecto a `backend/Cargo.toml`.

## Comandos útiles

```bash
# Suite de guardarraíles (RED/GREEN local):
openspec/tests/run.sh

# Pre-flight SDD (bloquea si no hay change activo aprobado):
source openspec/require-proposal.sh

# Pre-flight de workflows:
./openspec/validate-workflow.sh

# Revisar el PR #94:
gh pr view 94 --web
```
