# Changelog
## [0.4.28] - 2026-12-25

### Documentation

- *(handoff)* Re-sync con main y diagnóstico del GH_TOKEN 401
- *(ci)* Documenta release-automation y archiva el change #86
- Añade plans/PLAN-004.md (guardarraíles SDD, issue #93)
- Actualiza HANDOFF.md (#93 → PR #94)
- Cierra issue #93 (archiva PLAN-004 y actualiza HANDOFF)
- Añade plans/PLAN-005.md (release.yml shellcheck, issue #96)
- Cierra issue #96 (archiva PLAN-005 y actualiza HANDOFF)

### Miscellaneous Tasks

- *(openspec)* Añade guardarraíles SDD require-proposal.sh y validate-workflow.sh
- *(ci)* Deja release.yml limpio bajo shellcheck y activa la integración por defecto
## [0.4.27] - 2026-12-24

### Bug Fixes

- *(ci)* Usar github.token en release-prepare.yml en vez del PAT inválido

### Miscellaneous Tasks

- Release v0.4.27
## [0.4.26] - 2026-11-13

### Documentation

- Añado licencia MIT

### Miscellaneous Tasks

- Release v0.4.26
## [0.4.25] - 2026-11-11

### Documentation

- Archive PLAN-002 and refresh handoff after #78

### Miscellaneous Tasks

- Release v0.4.25
## [0.4.24] - 2026-11-11

### Documentation

- Documentar fix de vulnerabilidades y sincronizar development con main
- *(handoff)* Reflejar PR #79 fusionado y priorizar arreglo del GH_TOKEN
- *(openspec)* Add quality-gates change and spec (#78)
- Document quality gates (#78)

### Miscellaneous Tasks

- *(backend)* Sync Cargo.lock with version 0.4.23
- *(frontend)* Add eslint flat config and lint script
- Run clippy --all-targets and add frontend job
- Release v0.4.24

### Styling

- *(frontend)* Fix lint violations without behavior change

### Testing

- *(ci)* Use matches! in state mismatch check to satisfy clippy --all-targets
## [0.4.23] - 2026-11-11

### Miscellaneous Tasks

- Release v0.4.23
## [0.4.22] - 2026-11-02

### Bug Fixes

- *(ci)* Silencia clippy::double_must_use de async_trait (Rust 1.99)

### Documentation

- *(agents)* Poda del AGENTS.md (−72,6 %) y extracción del detalle a docs/
- *(agents)* Añade la sección Git Flow

### Miscellaneous Tasks

- Release v0.4.22
## [0.4.21] - 2026-10-01

### Bug Fixes

- *(auth)* Terminate OIDC sessions and block logout/refresh race

### Documentation

- Update OIDC guide and archive session-timeout specs

### Features

- *(auth)* Enforce idle and absolute session timeouts

### Miscellaneous Tasks

- Remove dead SSE infrastructure
- Remove dead SSE infrastructure
- Release v0.4.20 — remove dead SSE infrastructure
- Release v0.4.21

### Other

- Dedup migration — never to be used
- Dedup recovery migration — never to be used
## [0.4.20] - 2026-09-22

### Documentation

- Add OPENSPEC SDD + TDD workflow instructions
- Add OpenSpec specs and archive for dedup-table

### Features

- Dedup-table — permanent dedup records, fix pagination bug
- Dedup-table — permanent dedup records, fix pagination bug

### Miscellaneous Tasks

- Release v0.4.20

### Other

- V0.5.0

### Styling

- Apply cargo fmt formatting
## [0.4.19] - 2026-09-19

### Features

- Implement PKCE (S256) for OIDC authorization flow

### Miscellaneous Tasks

- Release v0.4.19
## [0.4.18] - 2026-09-14

### Miscellaneous Tasks

- *(deps-dev)* Bump vitest from 4.1.10 to 4.1.11 in /frontend
- Release v0.4.18
## [0.4.17] - 2026-09-13

### Miscellaneous Tasks

- Release v0.4.17
## [0.4.16] - 2026-09-13

### Miscellaneous Tasks

- Release v0.4.16

### Styling

- Format backend scheduler code
## [0.4.15] - 2026-09-07

### Bug Fixes

- *(feed)* Use browser User-Agent to avoid CDN blocking
- *(feed)* Use browser User-Agent to avoid CDN blocking

### Miscellaneous Tasks

- Release v0.4.15
## [0.4.14] - 2026-09-07

### Bug Fixes

- *(docker)* Copy pnpm-workspace.yaml and respect allowBuilds for esbuild

### Features

- *(feed)* Implement conditional HTTP caching with ETag, Last-Modified and content-hash

### Miscellaneous Tasks

- Release v0.4.14
## [0.4.13] - 2026-08-26

### Features

- Reorganize Settings view with Ant Design Tabs

### Miscellaneous Tasks

- Release v0.4.13
## [0.4.12] - 2026-08-26

### Bug Fixes

- Persist refreshed X tokens to database by passing DB reference to PublisherManager
- MAX_POSTS selects newest posts, published in chronological order

### Features

- Reconnect OAuth publishers with status endpoint and UI
- Publish settings (MAX_POSTS, MIN_DATE) and dry-run mode
- Implement OIDC refresh token support (#41)

### Miscellaneous Tasks

- Release v0.4.12
## [0.4.11] - 2026-08-25

### Bug Fixes

- MAX_POSTS selects newest posts

### Miscellaneous Tasks

- Release v0.4.11
## [0.4.10] - 2026-08-25

### Miscellaneous Tasks

- Release v0.4.10
## [0.4.9] - 2026-08-18

### Bug Fixes

- Persist refreshed X tokens to database by passing DB reference to PublisherManager
- Persist refreshed X tokens to database

### Miscellaneous Tasks

- Release v0.4.9
## [0.4.8] - 2026-08-13

### Documentation

- Add crate metadata (readme, homepage, keywords, categories)

### Features

- Add retry policy with exponential backoff for publishing (#31)
- Two-step X publishing with reply thread
- Two-step X publishing with reply thread

### Miscellaneous Tasks

- Release v0.4.8
## [0.4.7] - 2026-08-09

### Bug Fixes

- Add structured error logging with request/response context to all publishers

### Miscellaneous Tasks

- Release v0.4.7
## [0.4.6] - 2026-08-07

### Miscellaneous Tasks

- Release v0.4.6
## [0.4.5] - 2026-08-07

### Features

- Add repopulate option for failed publisher results

### Miscellaneous Tasks

- Release v0.4.5
## [0.4.4] - 2026-07-27

### Bug Fixes

- *(ci)* Use GH_PAT instead of GITHUB_TOKEN to trigger release workflow

### Miscellaneous Tasks

- Release v0.4.4
## [0.4.3] - 2026-07-27

### Miscellaneous Tasks

- Release v0.4.3

### Other

- Upgrade react-router-dom to v8.3.0 (CSRF security fix) (#27) (#28)
## [0.4.2] - 2026-07-27

### Miscellaneous Tasks

- Release v0.4.2
## [0.4.0] - 2026-07-27

### Bug Fixes

- *(ci)* Use github.token instead of secrets.GH_PAT for sync step
- *(ci)* Proper merge sync of development with main after release
- *(ci)* Add --manifest-path backend/ to all cargo commands
- *(ci)* Prevent recursive Prepare Release + explicit Release trigger

### Documentation

- Rewrite README to reflect current web app architecture
- Add populatrs.env.example with all env vars and fix README table

### Features

- Add YouTube API config, publisher manager, and feed publish endpoint
- Add cron-based schedule with settings UI and dashboard timing (#19)
- OIDC state, timezone-aware cron, Threads fix, cron presets

### Other

- 0.4.0 — Cron presets, YouTube publisher, docs

### Styling

- Add app icon to favicon and login page
## [0.3.10] - 2026-07-27

### Bug Fixes

- *(ci)* Proper merge sync of development with main after release
- *(ci)* Proper merge sync of development with main after release

### Miscellaneous Tasks

- Release v0.3.10
## [0.3.9] - 2026-07-27

### Bug Fixes

- *(ci)* Use github.token instead of secrets.GH_PAT for sync step

### Miscellaneous Tasks

- Release v0.3.9
## [0.3.8] - 2026-07-27

### Bug Fixes

- *(threads)* Persist token_expires_at to avoid 452 error on restart
- *(threads)* Persist token_expires_at to avoid 452 error on restart

### Miscellaneous Tasks

- Release v0.3.8
## [0.3.7] - 2026-07-26

### Miscellaneous Tasks

- Release v0.3.7

### Other

- 0.4.0 — OIDC state, timezone-aware cron, Threads fix
## [0.3.6] - 2026-07-26

### Bug Fixes

- *(threads)* Fix access_token as query param and user_id numeric parsing

### Miscellaneous Tasks

- Release v0.3.6
## [0.3.5] - 2026-07-25

### Features

- *(oauth)* Add OAuth flows for Threads and Mastodon publishers
- Improve publisher UI - replace switches with emojis, hide feed ID column, add test result modals
- Improve publisher UI and add OAuth flows for Threads/Mastodon

### Miscellaneous Tasks

- Release v0.3.5

### Other

- V0.4.0
## [0.3.4] - 2026-07-23

### Miscellaneous Tasks

- Use GH_PAT for git push in release-prepare to trigger Release workflow
- Fix release-prepare to use GH_PAT for git push
- Release v0.3.4
## [0.3.3] - 2026-07-23

### Bug Fixes

- LinkedIn OAuth redirect_uri must match backend URL exactly
- *(linkedin)* Normalize newlines and fix user_id in OAuth callback
- *(linkedin)* Normalize newlines and fix user_id in OAuth callback

### Miscellaneous Tasks

- Release v0.3.3
- Release v0.3.3
## [0.3.2] - 2026-07-23

### Features

- *(publishers)* Test, delete, edit fix and enabled toggle for publishers (#7)
- Add feed publication history with configurable retention (#9)
- Per-feed template overrides and publisher template refactor

### Miscellaneous Tasks

- Release v0.3.2

### Other

- 0.4.0
## [0.3.1] - 2026-07-21

### Miscellaneous Tasks

- Release v0.3.1
## [0.3.0] - 2026-07-21

### Features

- *(publishers)* Test, delete, edit fix and enabled toggle for publishers (#7) (#8)

### Miscellaneous Tasks

- Release v0.3.0
## [0.2.0] - 2026-07-15

### Features

- Storage config endpoint, schedule separation, pnpm migration, and dashboard improvements

### Miscellaneous Tasks

- Add crates.io publish job to release workflow
- Release v0.2.0

### Refactor

- Reestructuración completa a modelo Alloy
## [0.1.5] - 2026-06-23

### Miscellaneous Tasks

- Release v0.1.5
## [0.1.4] - 2026-06-23

### Bug Fixes

- Fix clippy warnings across codebase
- Fix clippy warnings across codebase

### Miscellaneous Tasks

- Release v0.1.4
- Add crates.io publish job to release workflow
## [0.1.3] - 2026-06-23

### Documentation

- Update README with professional badges and fixed URLs
- Update README with professional badges and fixed URLs

### Miscellaneous Tasks

- Configure gitflow with CI/CD workflows
- Use GITHUB_TOKEN instead of GH_PAT, add docker publish to ghcr
- Release v0.1.3

### Other

- 22:40.577175Z[0m [31mERROR[0m [2mdime[0m[2m:[0m You exceeded your current quota, please check your plan and billing details. For more information on this error, read the docs: https://platform.openai.com/docs/guides/error-codes/api-errors.
- V0.1.3
