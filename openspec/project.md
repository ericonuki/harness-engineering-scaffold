# Project — Harness Engineering Pilot

## North star

Prove that a single capability can be operated as a measurable, replayable
system — not just a clever agent. By the end of the pilot, this sentence must
be true with real numbers:

> *On task class X, we run N tasks/day at $C/task with S% success and H%
> human-override rate, with full replay and rollback.*

## In scope

- **One** task class, defined in `openspec/specs/`.
- One sandboxed environment, one agent version family (`pilot-vN`).
- Frozen eval set of 50–200 cases.
- Trajectory store, dashboard, human review queue.

## Out of scope (for now)

- Multiple task classes
- Production traffic
- UI polish
- Cross-agent orchestration / multi-agent populations
- Fine-tuning (use weights as given; tune environment and tools instead)

## Success criteria

The pilot is **complete** when all are true:

1. ≥ 80% of eval tasks pass without human override on the latest agent version.
2. p95 cost-per-task and latency are documented and trending stable or down.
3. Any failed task can be replayed deterministically from `trajectories/`.
4. Any human override produces a structured signal that flows back to evals.
5. An OpenSpec proposal can be opened, accepted, implemented, and archived
   end-to-end without anyone editing files outside the OpenSpec contract.

## Non-negotiables

- **Spec → Eval → Env → Agent** order. Never out of order.
- Capability tokens (filesystem/network scope) live in the **environment**,
  not the prompt.
- Every agent run produces a trajectory row. Audited weekly for completeness.

## Glossary (project-specific)

- **Capability**: a unit of agent competence with its own spec, evals, grader.
- **Change proposal**: an OpenSpec change under `openspec/changes/` that
  adds, modifies, or retires a capability.
- **Trajectory**: the full record of one agent run — task, env state, tool
  calls, outputs, cost, latency, outcome.
- **Override**: a human edit applied between the agent's proposed action and
  the final accepted output. Tracked as a first-class metric.
