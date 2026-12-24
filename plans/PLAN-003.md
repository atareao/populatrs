# PLAN-003 — release-prepare.yml sin PAT (token integrado)

- **Issue:** #86 — Arreglar el 401 de `release-prepare.yml`
- **OpenSpec change:** `release-gh-token-trigger`
- **Rama:** `hotfix/release-gh-token-trigger` (desde `origin/main`)
- **Estado:** propuesta (pendiente de aprobación)
- **Fecha:** 2026-11-11 (retomado 2026-12-24)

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

## Tareas
- [ ] 1. Escribir los artefactos OpenSpec del change `release-gh-token-trigger` y este plan.
- [ ] 2. Aprobación explícita del usuario → `touch .approved`.
- [ ] 3. Aplicar el cambio en `release-prepare.yml` (`actions: write`; `github.token` en los
  dos pasos; `rg 'GH_PAT'` vacío; `actionlint` en verde).
- [ ] 4. (Opcional) `openspec/validate-workflow.sh` para RED/GREEN local.
- [ ] 5. GREEN remoto: push a `main`, verificar todos los pasos en `success` y el dispatch de
  `Release` en el tag `v<VERSION>`.
- [ ] 6. `docs/release-automation.md`, borrar el secret `GH_PAT`, archivar el change y este plan.

## Criterios de aceptación
- [ ] `rg -n 'GH_PAT' .github/workflows/` sin resultados.
- [ ] El siguiente run de `release-prepare.yml` en `main` totalmente en verde.
- [ ] `Release` disparado para el tag nuevo.
- [ ] `development` contiene el commit de release.

## Fuera de alcance
- `backend/Cargo.lock` desincronizado (0.4.23 vs 0.4.25) — merece su propio change.
- Regenerar el PAT (descartado por el usuario).