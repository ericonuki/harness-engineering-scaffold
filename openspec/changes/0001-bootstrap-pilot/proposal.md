# 0001-bootstrap-pilot: Stand up the pilot scaffold

> **Status:** accepted (this proposal documents the scaffold itself —
> retained as a worked example of an archived change)

## Why

Before any agent runs, the pilot needs a deterministic substrate: OpenSpec
contract, graphify map, eval scaffolding, environment sandbox, trajectory
store, and a versioned agent definition. Without these, "did the agent
succeed?" has no testable answer and trajectory data has nowhere to land.

Trajectory data we did *not* have (because there were no trajectories yet)
made this proposal a structural necessity, not an evidence-driven one.
Subsequent proposals must cite trajectory evidence.

## What changes

- Adds capability `doc-code-sync` as the worked-example task class.
- Adds eval scaffolding (`evals/run.py`, grader, 3 example tasks).
- Adds env sandbox (`env/sandbox/Dockerfile`) and one tool (`example_tool.py`).
- Adds trajectory store schema (`trajectories/schema.sql`).
- Adds agent definition `pilot-v0`.
- Adds dashboard SQL queries (`dashboard/metrics.sql`).
- Adds PowerShell scripts under `scripts/` for bootstrap and eval runs.

## Blast radius (graphify nodes)

Initial scaffold — graph not yet generated. Run `./scripts/refresh-graph.ps1`
after merging this change.

## Success measure

- `./scripts/run-evals.ps1 -Capability doc-code-sync -Agent pilot-v0` exits 0.
- `trajectories/store.duckdb` contains ≥ 3 rows after the eval run.
- `dashboard/metrics.sql` produces a non-empty result set.

## Risks

- **Worked-example capability becomes load-bearing.** Mitigation: explicit
  "REPLACE THIS" notes throughout. Delete `doc-code-sync` once a real task
  class is picked.
- **Copy-pasted from a template, drags hidden assumptions.** Mitigation:
  the scaffold was built from a blank directory; no template files survived.
- **OpenSpec discipline lapses week 1.** Mitigation: `CLAUDE.md` enforces it
  as a hard rule for any AI agent acting on the repo.
