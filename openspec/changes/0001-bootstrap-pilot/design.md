# Design notes — 0001-bootstrap-pilot

## Why doc-code-sync as the worked example

It exercises the full stack with minimum invention:

- **Graphify-native:** the grader IS `graphify-propagate --audit`. No bespoke
  scoring logic needed for a demo run.
- **Bounded:** one doc, one code subtree per task. No multi-file
  orchestration. Easy to freeze eval cases.
- **Reversible:** doc edits are cheap to revert. Low risk while we're still
  proving the scaffold works.
- **Replayable:** code state is identified by a commit SHA. Fixtures
  trivial.
- **Real-world useful:** even if you discard the example, the *grader pattern*
  (audit-mode diff is empty) generalizes to many drift-detection tasks.

## Why versioned agent definitions, not prompt files

A prompt file invites in-place editing, which destroys trajectory
comparability. By treating an agent definition as a CHANGELOG-tracked artifact
(`pilot-v0.md` → `pilot-v1.md`), every behavior shift is intentional and
reviewable. This is the fleet-engineering primitive that matters most.

## Why DuckDB for trajectories

- One file. Trivial to back up, share, replay.
- SQL is the right query interface for "what failed last week."
- Can ingest Parquet directly if/when trajectory volume outgrows a single
  file.
- No daemon. No port. No auth surface.

We considered SQLite (works), Parquet-only (no ad-hoc queries), Postgres
(operational overhead). DuckDB wins for week-1 simplicity with a clean exit
path to larger systems.

## Why PowerShell scripts as primary

Primary developer runs Windows. Scripts call cross-platform tools (Python,
Docker, the openspec CLI) so the substance is portable; only the wrapper is
Windows-flavored. Equivalent shell scripts can be added under `scripts/sh/`
later if needed.

## Open questions deferred to later changes

- Where does the human review queue UI live? Likely a separate small service
  reading from `trajectories/store.duckdb`. Out of scope for bootstrap.
- Should `pilot-v0` use Claude Code directly, or a thin SDK wrapper? v0 uses
  Claude Code (skill: `/work`); a wrapper can be introduced when multi-agent
  fan-out becomes a need.
- Multi-model consensus on irreversible actions: out of scope until we have
  a "promote to production" surface to gate.
