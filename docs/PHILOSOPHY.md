# Philosophy — why this layout

This pilot is shaped by a thesis: the next leverage after harness
engineering is **environment + fleet engineering**. The repo layout is
the thesis made physical.

## Five claims, five directories

### 1. *"What" must be separable from "how"* — `openspec/`

Mixing intent with implementation makes systems impossible to evolve.
OpenSpec separates accepted contracts (`specs/`) from active proposals
(`changes/`). An agent acting on this repo can answer "am I in scope?"
by reading a single file, not by reverse-engineering code.

### 2. *Make the world legible before you make agents smarter* — `graphify-out/`

Most agent failures look like reasoning failures and are actually
environment legibility failures. Graphify gives the agent (and humans) a
single, queryable map of the project. When a doc and code drift, the
graph notices. When a spec is orphan, the graph notices. The agent gets
to focus on action because the world has been pre-described.

### 3. *Without an eval, "did it work?" is an opinion* — `evals/`

Frozen tasks + a grader + a runner = the only structure that turns
"agent quality" into a number. Everything that calls itself an
improvement must move a number on this set. No exceptions.

### 4. *Determinism is a feature of the environment, not the prompt* — `env/`

If a tool can't be replayed, a failed run can't be debugged. If a model
call can't be replayed, an eval can't be trusted. Determinism lives in
the runtime layer (seeded RNG, recorded tool fixtures, recorded LLM
responses), not in clever prompting.

### 5. *Treat agents like services* — `agents/` + `trajectories/`

Versioned, with CHANGELOGs, with SLOs, with rollback. A prompt edited in
place is a service silently mutated in production — the worst kind of
operational hazard. Trajectories are the audit log: every run, every
tool call, every cost.

## Three discipline rules that hurt now and pay later

1. **Spec → Eval → Env → Agent order.** Never out of order. The temptation
   is to start with the agent because that's the fun part. That temptation
   is exactly why most pilots produce demos instead of systems.

2. **Capability tokens, not prompted permissions.** "Please don't delete
   prod" is not a permission boundary. A credential that can't is.

3. **Cost and latency from day one.** "We'll add observability later"
   means you'll discover at month three that your great agent costs $4/task.

## What this pilot is NOT a thesis on

- Which model is best (use what you have)
- Multi-agent populations (premature)
- Fine-tuning (premature)
- UI (only the review queue matters, and only after the agent works)

## How to know the philosophy is working

You can answer all five with a number:

1. How many capabilities are accepted vs proposed?
2. How fresh is the graphify map?
3. What's the pass rate on each capability's frozen eval set?
4. Can you replay any failing trajectory deterministically?
5. What is the cost-per-task trend across agent versions?

If any answer is "I don't know," the corresponding discipline has slipped.
