# Harness Engineering Pilot

A starter scaffold for piloting the next step beyond harness engineering:
**environment engineering + fleet engineering**.

## Operating principle

> **OpenSpec is the gate. Graphify is the map. Evals are the verdict.**

| Layer | Question it answers | Lives in |
|---|---|---|
| OpenSpec | *What* should the agent do? | `openspec/` |
| Graphify | *Where* in the world is it acting? | `graphify-out/` |
| Eval | Did it actually do it? | `evals/` |
| Environment | Can we reproduce the run? | `env/` |
| Agent | How is the work performed? | `agents/` |
| Trajectory | What happened? | `trajectories/` |
| Dashboard | Is the system improving? | `dashboard/` |

**A capability without a spec, a graph node, and an eval doesn't exist in this pilot.**

## The worked example

This repo ships with one capability — **`doc-code-sync`** — wired end-to-end:
an agent that keeps a designated doc accurate to the code it describes, using
graphify-propagate audit mode as the grader.

It exists to demonstrate the pattern. Delete it once you've picked your real
task class. See [`docs/PICK-YOUR-TASK.md`](docs/PICK-YOUR-TASK.md).

## Quickstart

```powershell
# 1. Bootstrap (creates trajectory store, runs initial graphify)
./scripts/bootstrap.ps1

# 2. Run the example evals against the example agent
./scripts/run-evals.ps1 -Capability doc-code-sync -Agent pilot-v0

# 3. View baseline numbers
./scripts/show-metrics.ps1
```

## Skills used

This pilot assumes the following Claude Code skills are available globally:

| Skill | Role | When |
|---|---|---|
| `graphify` | Generate knowledge graph of repo | Day 1, then nightly |
| `graphify-propagate` | Detect doc/code drift | Every spec change |
| `spec` | Author OpenSpec proposals | Per capability |
| `spec-review` | Adversarial spec critique | Before any impl |
| `spec-tweaker` | Apply spec feedback | After review |
| `work` | Execute against a spec | Implementation |
| `review` / `multimodel-review` | Pre-merge gate | Before archive |
| `evolve` | Tune agents from trajectories | Week 6+, not before |

See `.claude/SKILLS.md` for the full discipline around when each fires.

## Repo layout

```
.
├── openspec/         # the "what" — specs and change proposals
├── graphify-out/     # the "where" — generated knowledge graph (gitignored binary, committed audit)
├── evals/            # the "done" — frozen tasks, graders, run history
├── env/              # the "reproducible where" — sandbox, tools, fixtures, seeds
├── agents/           # versioned agent definitions with a CHANGELOG
├── trajectories/     # the durable asset — append-only run log (DuckDB)
├── dashboard/        # SQL views over trajectories: cost, latency, success, override
├── scripts/          # PowerShell wrappers for common operations
├── docs/             # human-facing docs (philosophy, pick-your-task, etc.)
├── .claude/          # Claude Code config: settings, skills discipline
├── CLAUDE.md         # project memory loaded into Claude Code sessions
└── README.md
```

## What this pilot is for

The deliverable is not "we built an agent." The deliverable is a sentence with
numbers in it:

> *"On task class X, we run N tasks/day at $C/task with S% success and H%
> human-override rate, with full replay and rollback."*

That sentence is what unlocks fleet scale.

## What this pilot is NOT for

- Demos
- Production traffic (yet)
- More than **one task class** at a time
- Optimizing prompts before evals stabilize
- Skipping the spec → eval → env → agent order
