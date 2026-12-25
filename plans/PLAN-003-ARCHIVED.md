# PLAN-003 — release-prepare.yml sin PAT (token integrado)

- **Issue:** #86 — Arreglar el 401 de `release-prepare.yml`
- **OpenSpec change:** `release-gh-token-trigger`
- **Rama:** `hotfix/release-gh-token-trigger` → PR #91 a `main`
- **Estado:** completado y archivado
- **Fecha:** 2026-11-11 (cerrado 2026-12-24)

## Objetivo
Eliminar la dependencia del secret inválido `GH_PAT` en `release-prepare.yml` usando el
token integrado `${{ github.token }}` con los permisos mínimos (`contents: write`,
`actions: write`), restaurando la cadena de release (dispatch de `Release` y sync de
`development`).

## Alcance
Solo `.github/workflows/release-prepare.yml`. Sin cambios de código, API ni runtime.

## Baseline (RED)
- Runs en `main` con fallo: `42975025287`, `42974480207`, `42968256546`.
- Error: `HTTP 401: Bad credentials` en *Trigger Release workflow*; *Sync development with
  main* queda `skipped`.

## Verificación (GREEN)
- Run `51639346683` en `main` (tras el merge del PR #91): todos los pasos en `success`,
  incluidos *Trigger Release workflow* y *Sync development with main*.
- Tag `v0.4.27` creado y workflow `Release` despachado (run `51639533859`, `success`).
- `development` sincronizada con `main`.

## Tareas
- [x] 1. Escribir los artefactos OpenSpec del change `release-gh-token-trigger` y este plan.
- [x] 2. Aprobación explícita del usuario → `touch .approved`.
- [x] 3. Aplicar el cambio en `release-prepare.yml` (`actions: write`; `github.token` en los
  dos pasos; `rg 'GH_PAT'` vacío; `actionlint` en verde).
- [x] 4. (Opcional) `openspec/validate-workflow.sh` para RED/GREEN local — no implementado en esta ronda.
- [x] 5. GREEN remoto: push a `main`, todos los pasos en `success` y dispatch de `Release` en `v0.4.27`.
- [x] 6. `docs/release-automation.md`, borrar el secret `GH_PAT`, archivar el change y este plan.

## Criterios de aceptación
- [x] `rg -n 'GH_PAT' .github/workflows/` sin resultados.
- [x] El siguiente run de `release-prepare.yml` en `main` totalmente en verde.
- [x] `Release` disparado para el tag nuevo (`v0.4.27`).
- [x] `development` contiene el commit de release.

## Fuera de alcance
- `backend/Cargo.lock` desincronizado (0.4.23 vs 0.4.25) — merece su propio change.
- Regenerar el PAT (descartado por el usuario).