# Release automation

## Qué es
Cadena de liberación automática del repositorio: cada push a `main` prepara una release
(bump de versión con vampus, changelog con git-cliff, commit y tag), despacha el workflow
`Release` sobre el nuevo tag y sincroniza `development` con `main`.

## Ficheros implicados
- `.github/workflows/release-prepare.yml` — prepara la release (bump, changelog, tag, dispatch, sync).
- `.github/workflows/release.yml` — construye y publica artefactos (ghcr.io) y publica en crates.io.
- `.vampus.yml` — versión actual y patrón.

## Cómo funciona
1. Un `push` a `main` (o `workflow_dispatch`) dispara `release-prepare.yml`.
2. Determina el tipo de bump desde los commits (major/minor/patch) y ejecuta `vampus upgrade`.
3. Genera `CHANGELOG.md` con git-cliff para el nuevo tag, hace commit `chore: release vX.Y.Z`,
   crea el tag y lo empuja.
4. **Trigger Release workflow**: `gh workflow run Release --ref vX.Y.Z` (requiere `actions: write`).
5. **Sync development with main**: fusiona `main` en `development` y lo empuja.
6. `release.yml` se ejecuta sobre el tag (build x86_64/aarch64, subida a ghcr.io, `cargo publish`).

## Autenticación (decisión)
El workflow usa **`${{ github.token }}`** (token integrado del workflow), no un PAT.
- El bloque `permissions:` declara `contents: write` (commit, tag, push y sync) y `actions: write`
  (para despachar `Release` con `workflow_dispatch`).
- Se eliminó el secret `GH_PAT`, que era la causa del `HTTP 401: Bad credentials` en el paso
  *Trigger Release workflow*.

## Efecto colateral aceptado
Los commits empujados con `github.token` **no** disparan otros workflows. Por tanto, el commit de
sincronización en `development` **no** dispara `ci.yml`. Mitigación: la sincronización fusiona un
`main` ya verificado; el head resultante de `development` puede verificarse manualmente si hiciera falta.

## Configuración / variables
- Secret `CARGO_REGISTRY_TOKEN` para `cargo publish`.
- `default_workflow_permissions: read` a nivel de repositorio; el bloque `permissions:` del workflow
  eleva los scopes necesarios.

## Cómo verificar
```bash
ID=$(gh run list --workflow=release-prepare.yml --limit 1 --json databaseId --jq '.[0].databaseId')
gh run view "$ID" --json jobs --jq '.jobs[].steps[] | "\(.conclusion) \(.name)"'   # todos success
gh run list --workflow=release.yml --limit 3
rg -n 'GH_PAT' .github/workflows/            # sin resultados
actionlint .github/workflows/release-prepare.yml
```

## Decisiones y follow-ups
- Se descartó regenerar el PAT: el token integrado tiene menor mantenimiento y scope mínimo.
- Efecto colateral documentado (el sync no dispara `ci.yml`).
- Follow-up pendiente: drift de versión en `backend/Cargo.lock` (ver `HANDOFF.md`) — merece su propio change.