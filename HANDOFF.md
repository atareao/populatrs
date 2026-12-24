# HANDOFF

## Estado (2026-12-24)

**Issue #93 RESUELTO — PR #94 FUSIONADO en `development` (`22021b9`).**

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

### Nota de cierre
- CI del PR #94 en verde (`test`, `frontend`). Fusionado con merge commit.
- Issue **#93 sigue OPEN**: el `Closes #93` solo se resuelve al promover
  `development` → `main` en el próximo release (rama por defecto = `main`).
- `plans/PLAN-004-ARCHIVED.md`. Ramas `feature/openspec-guardrails` y
  `chore/close-93-plan` pueden borrarse tras el merge.

### ⚠️ Estado del repo (cosas que NO se deben perder)
- Siguen **dos `git stash` PENDIENTES** (no borrar):
  - `stash@{0}: handoff-pre-closure-86`.
  - `stash@{1}: wip: backend/Cargo.lock 0.4.23->0.4.25 (ajeno, lock desincronizado)`.

## Tareas pendientes (próximas sesiones)
1. **Follow-ups de lint del frontend** (del PR #81; requieren su propio change proposal):
   - Estado write-only `retryPolicy`/`publishSettings` en `Settings.tsx` + sus 4 setters.
   - `OAuthCallback.tsx`: inicializador perezoso en `useState` (retirar `eslint-disable`).
   - Mover `CRON_PRESETS` (`Settings.tsx:42`) a un módulo de constantes; subir
     `react-refresh/only-export-components` a `error` en `frontend/eslint.config.js`.
2. **Hygiene:** conviven `plans/PLAN-001.md` y `plans/PLAN-001-ARCHIVED.md` (duplicado obsoleto).
3. **`backend/Cargo.lock` desincronizado** respecto a `backend/Cargo.toml`.
4. **Follow-up de #93:** nits shellcheck pre-existentes en `.github/workflows/release.yml`
   (SC2086, `$GITHUB_ENV` sin comillas); al arreglarlos se puede activar `--shellcheck`.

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
