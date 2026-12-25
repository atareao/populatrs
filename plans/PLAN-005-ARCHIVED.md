# PLAN-005 — release.yml limpio bajo shellcheck (follow-up #93)

- **Issue:** #96 (🔧 chore(ci): release.yml limpio bajo shellcheck — follow-up #93)
- **Rama:** `feature/release-shellcheck-clean` (desde `development`) → PR a `development`
- **Change OpenSpec:** `openspec/changes/release-shellcheck-clean/`
- **Estado:** Cerrado (PR #97 fusionado en `development`)

## Objetivo

Cerrar el follow-up del change `openspec-guardrails` (issue #93): dejar `.github/workflows/` limpio bajo la integración shellcheck de `actionlint` y activarla por defecto en el pre-flight `openspec/validate-workflow.sh`.

## Baseline (antes)

`actionlint` con shellcheck ON falla con 2 hallazgos SC2086 en `.github/workflows/release.yml` (líneas 44 y 47): `echo "ARTIFACT=..." >> $GITHUB_ENV` sin comillas.

## Alcance

- `.github/workflows/release.yml`: citar `$GITHUB_ENV` (2 líneas, no funcional).
- `openspec/validate-workflow.sh`: shellcheck ON por defecto; flag `--no-shellcheck` de escape.
- Tests + `docs/sdd-guardrails.md`.

## No-objetivos

- No cambia el comportamiento del pipeline de release (citar `$GITHUB_ENV` es un no-op).

## Decisiones

1. Citar `$GITHUB_ENV` (la ruta nunca lleva espacios) → satisface SC2086 sin cambiar runtime.
2. Shellcheck ON por defecto en `validate-workflow.sh` (`--no-shellcheck` para desactivarlo).
3. Tests en ambas direcciones: fixture con SC2086 falla por defecto y pasa con `--no-shellcheck`.
4. En el spec delta, el escenario heredado "Shellcheck integration is opt-in" conserva su nombre (el validador de OpenSpec no permite renombrarlo) aunque su cuerpo pasa a describir `--no-shellcheck`.

## Tareas

- [x] 1.1 Scaffold del change `release-shellcheck-clean`.
- [x] 1.2 proposal.md + design.md + tasks.md + spec delta (`ci/workflow-validation`).
- [x] 1.3 Aprobación explícita + `.approved`.
- [x] 2. RED: tests (fixture SC2086 → falla por defecto; `--no-shellcheck` → pasa).
- [x] 3. GREEN: `release.yml` citado; `validate-workflow.sh` con shellcheck ON; suite 19/19; actionlint y shellcheck limpios.
- [x] 4.1 `docs/sdd-guardrails.md` actualizado (decisión invertida).
- [x] 5.1 REFACTOR + rerun.
- [x] 5.2 Archivar change (`openspec archive release-shellcheck-clean --yes`) + cleanup.
- [x] 5.3 PR #97 a `development` fusionado; plan archivado.

## Criterios de aceptación

- [x] `actionlint` con shellcheck ON pasa sobre `.github/workflows/`.
- [x] `openspec/tests/run.sh` en verde (19/19).
- [x] `docs/sdd-guardrails.md` refleja la decisión invertida.