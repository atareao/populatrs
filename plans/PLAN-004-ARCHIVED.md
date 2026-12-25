# PLAN-004 — Guardarraíles SDD: require-proposal.sh y validate-workflow.sh

- **Issue:** #93 (🔧 chore: guardarraíles SDD — require-proposal.sh y validate-workflow.sh)
- **Rama:** `feature/openspec-guardrails` (desde `development`) → PR a `development`
- **Change OpenSpec:** `openspec/changes/openspec-guardrails/`
- **Estado:** Cerrado (PR #94 fusionado en `development`)

## Objetivo

Crear los dos scripts que `AGENTS.md` (sección I) exige como pre-flight obligatorio y que no existían, cerrando la inconsistencia entre la norma y la realidad del repo:

- `openspec/require-proposal.sh` — guardarraíl SDD: bloquea leer/escribir `backend/src/**/*.rs` y `frontend/src/**/*.{ts,tsx}` sin un change activo con marca `.approved`.
- `openspec/validate-workflow.sh` — pre-flight CI: `actionlint` + invariantes de #86 (sin `secrets.GH_PAT`; `release-prepare.yml` con `contents: write` y `actions: write`).

## Alcance

- Scripts + tests bash sin dependencias (`bats` no está instalado).
- Documentación en `docs/sdd-guardrails.md`.
- Alinear el wording de `AGENTS.md` y `docs/workflow-sdd-tdd.md` (un change activo NO aprobado ahora falla, no avisa).

## No-objetivos

- No se toca `release.yml` (los hallazgos shellcheck pre-existentes quedan como follow-up).
- No se extiende el guard a otras extensiones (`frontend/src/**/*.js`).

## Decisiones

1. Crear los scripts (no rebajar `AGENTS.md`).
2. Activo = dir en `openspec/changes/` (sin `archive/`) con `proposal.md`; aprobado = `.approved`.
3. Activo-sin-aprobar → falla (exit != 0).
4. Sourceable y ejecutable (`return`/`exit` según `${BASH_SOURCE[0]}` vs `$0`).
5. Bash; tests bash plano.
6. `validate-workflow.sh`: integración shellcheck de actionlint desactivada por defecto (`-shellcheck=`); `--shellcheck` la activa; `--require-actionlint` exige actionlint en CI.

## Tareas

- [x] 1.1 Scaffold del change `openspec-guardrails`.
- [x] 1.2 proposal.md + design.md + tasks.md + 2 spec deltas (`tooling/sdd-guardrails`, `ci/workflow-validation`).
- [x] 1.3 Aprobación explícita del usuario + `.approved`.
- [x] 2. RED: tests bash de ambos scripts.
- [x] 3. GREEN: `require-proposal.sh` + `validate-workflow.sh`; suite en verde; `shellcheck` limpio.
- [x] 4.1 `docs/sdd-guardrails.md`.
- [x] 4.2 Alinear `docs/workflow-sdd-tdd.md` y `AGENTS.md`.
- [x] 5.1 REFACTOR + rerun.
- [x] 5.2 Archivar change (`openspec archive openspec-guardrails --yes`) + cleanup.
- [x] 5.3 PR #94 a `development` fusionado; plan archivado.

## Criterios de aceptación

- [x] Ambos scripts existen, con tests en verde (17/17).
- [x] Documentados en `docs/sdd-guardrails.md`.
- [x] `AGENTS.md` y el repo consistentes.
