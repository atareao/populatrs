# HANDOFF

## Estado (2026-12-24)

**Sesión cerrada: issue #86 RESUELTO y verificado en producción.**

### Issue #86 — `release-prepare.yml` sin PAT — HECHO
- Causa: `secrets.GH_PAT` inválido → `HTTP 401: Bad credentials` en *Trigger Release workflow*;
  *Sync development with main* quedaba `skipped`.
- Fix: `${{ github.token }}` en ambos pasos + `actions: write` en el bloque `permissions:`
  (mantiene `contents: write`).
- PR #91 (hotfix → main) fusionado. **GREEN**: run `51639346683` en `main` con TODOS los pasos en
  `success`; tag `v0.4.27`; workflow `Release` despachado (run `51639533859`, success);
  `development` sincronizada.
- Secret `GH_PAT` eliminado del repositorio.
- Change `release-gh-token-trigger` archivado en
  `openspec/changes/archive/2026-12-24-release-gh-token-trigger/`; el delta está fusionado en
  `openspec/specs/ci/release-automation/spec.md`.
- Escrito `docs/release-automation.md` y `plans/PLAN-003-ARCHIVED.md`.

### ⚠️ Estado del repo (cosas que NO se deben perder)
- Hay **dos `git stash` PENDIENTES** (no borrar):
  - `stash@{0}: handoff-pre-closure-86` (contenido previo de este HANDOFF, ya volcado aquí).
  - `stash@{1}: wip: backend/Cargo.lock 0.4.23->0.4.25 (ajeno, versión en lock desincronizada)`.
- Efecto colateral aceptado y documentado: el commit de sincronización empujado con `github.token`
  **no** dispara `ci.yml` en `development`.

## Tareas pendientes (próximas sesiones)
1. **Follow-ups de lint del frontend** (del PR #81; requieren su propio change proposal):
   - Eliminar el estado write-only `retryPolicy`/`publishSettings` de `Settings.tsx` y sus 4 setters.
   - `OAuthCallback.tsx`: inicializador perezoso en `useState` para retirar su `eslint-disable`.
   - Mover `CRON_PRESETS` (`Settings.tsx:42`) a un módulo de constantes y subir
     `react-refresh/only-export-components` a `error` en `frontend/eslint.config.js`.
2. **Inconsistencia:** `AGENTS.md` exige `source openspec/require-proposal.sh` y
   `openspec/validate-workflow.sh` como pre-flight, pero ninguno existe. Decidir: crearlos o
   quitar la exigencia.
3. **Hygiene:** conviven `plans/PLAN-001.md` y `plans/PLAN-001-ARCHIVED.md` (duplicado obsoleto).
4. **Nuevo:** `backend/Cargo.lock` desincronizado respecto a `backend/Cargo.toml`.

## Comandos útiles

```bash
# Ver el último run de release-prepare y el estado de cada paso
ID=$(gh run list --workflow=release-prepare.yml --limit 1 --json databaseId --jq '.[0].databaseId')
gh run view "$ID" --json jobs --jq '.jobs[].steps[] | "\(.conclusion) \(.name)"'

gh run list --workflow=release-prepare.yml --limit 5
gh secret list
rg -n 'GH_PAT' .github/workflows/     # debe quedar vacío
actionlint .github/workflows/release-prepare.yml
```