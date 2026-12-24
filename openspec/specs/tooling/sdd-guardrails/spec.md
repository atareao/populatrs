# tooling/sdd-guardrails Specification

## Purpose
Defines the pre-flight guard that enforces Phase 1 (SDD) of the repository workflow: no
protected source file under `backend/src/` or `frontend/src/` may be read or written unless
there is an active and explicitly approved change proposal in `openspec/changes/`.

## Requirements

### Requirement: Guard identifies protected source paths
`openspec/require-proposal.sh` SHALL treat `backend/src/**/*.rs` and
`frontend/src/**/*.{ts,tsx}` as protected source paths. When invoked with one or more path
arguments it SHALL enforce the guard only if at least one argument matches a protected path;
when invoked with no arguments it SHALL enforce the guard unconditionally (conservative
blanket pre-flight).

#### Scenario: Protected path argument triggers the guard
- **WHEN** the script is invoked with an argument matching `backend/src/main.rs`
- **THEN** it enforces the approved-change requirement

#### Scenario: Non-source argument does not trigger the guard
- **WHEN** the script is invoked with an argument such as `docs/readme.md`
- **THEN** it exits 0 without requiring a change proposal

#### Scenario: No arguments enforces the guard
- **WHEN** the script is invoked with no arguments
- **THEN** it enforces the approved-change requirement

### Requirement: Guard requires an active change proposal
`openspec/require-proposal.sh` SHALL consider a change proposal active when a directory exists
directly under `openspec/changes/` (excluding `openspec/changes/archive/`) containing a
`proposal.md` file. When the guard is enforced and no active change proposal exists, the
script SHALL exit with a non-zero status and print a clear message instructing the user to
create one.

#### Scenario: No active change
- **WHEN** the guard is enforced and `openspec/changes/` contains no active (non-archive)
  proposal
- **THEN** the script exits non-zero
- **AND** it prints a message telling the user to run `openspec new change <feature>`

### Requirement: Guard requires explicit approval of the active change
`openspec/require-proposal.sh` SHALL consider a change proposal approved when it contains an
empty `.approved` marker file. When the guard is enforced and active change proposals exist
but none is approved, the script SHALL exit non-zero and print a message asking for explicit
user approval. When at least one approved active change exists, the script SHALL exit 0.

#### Scenario: Active but unapproved
- **WHEN** the guard is enforced and the only active change lacks the `.approved` marker
- **THEN** the script exits non-zero
- **AND** it prints a message asking for explicit approval of the change

#### Scenario: Approved active change
- **WHEN** the guard is enforced and an active change contains the `.approved` marker
- **THEN** the script exits 0

### Requirement: Guard is safe to source and to execute
`openspec/require-proposal.sh` SHALL be usable both as `source openspec/require-proposal.sh`
and as a directly executed script, without terminating the caller's shell when sourced.

#### Scenario: Sourced usage does not exit the shell
- **WHEN** the script is sourced by a shell and the guard fails
- **THEN** the shell keeps running
- **AND** the `source` command reports a non-zero status

#### Scenario: Direct execution returns the status
- **WHEN** the script is executed directly and the guard fails
- **THEN** the process exits non-zero
