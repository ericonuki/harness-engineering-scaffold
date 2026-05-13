# Project memory — Harness Engineering Pilot

## What this project is

A pilot exploring the move from harness engineering to **environment + fleet
engineering**. The unit of work is an OpenSpec change. The unit of truth is
an eval. Graphify is the substrate for understanding *what* is being acted on.

## Hard rules

1. **No implementation without an accepted OpenSpec proposal in `openspec/changes/`.**
   If asked to code something undefined, refuse and run `/spec` first.

2. **No spec without evals.** A proposal that doesn't add eval cases under
   `evals/tasks/<capability>/` is not ready to accept.

3. **No agent change without a CHANGELOG bump.** `agents/CHANGELOG.md` records
   every behavior-affecting change. If trajectories before and after the change
   are not comparable, the change is too big.

4. **Run graphify after any structural change.** `./scripts/refresh-graph.ps1`
   regenerates `graphify-out/`. Commit the audit, gitignore the binary.

5. **Every agent run writes to `trajectories/store.duckdb`.** No exceptions.
   See `trajectories/schema.sql` for the contract.

6. **Determinism over cleverness.** If a tool can't be replayed from
   `env/fixtures/`, it isn't ready for the eval loop.

## When the user says…

- "Add a capability" → run `/spec` to draft an OpenSpec proposal under
  `openspec/changes/<change-id>/`. Do NOT touch `openspec/specs/` directly.
- "Implement X" → check that `openspec/changes/` has an accepted proposal
  named `X`. If not, stop and produce one first.
- "It's not working" → first query `trajectories/store.duckdb` for the failing
  task_id. Don't speculate from the prompt.
- "Add a tool" → it goes in `env/tools/` with a recorded fixture and a typed
  signature, not in an agent prompt.
- "Tune the prompt" → don't. Check whether the **tool surface** or **spec** is
  ambiguous first. Prompt-tuning is the last resort, not the first.

## Skills discipline

Pilot subset (use these freely):
`graphify`, `graphify-propagate`, `spec`, `spec-review`, `spec-tweaker`,
`work`, `review`, `multimodel-review`, `evolve` (week 6+ only).

Explicitly out of scope for now (don't reach for them):
`find-bugs`, `refactor`, `simplify`, `cypress`, `estimate`, `standup`,
`pr-check`, `debug`. They're great skills but pilot scope discipline matters
more than coverage.

## Directory pointers

- Philosophy and the "why": `docs/PHILOSOPHY.md`
- How to pick a task class: `docs/PICK-YOUR-TASK.md`
- OpenSpec usage: `openspec/AGENTS.md`
- Trajectory schema: `trajectories/schema.sql`
- Dashboard queries: `dashboard/metrics.sql`
