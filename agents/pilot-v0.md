# pilot-v0

> **Status:** v0 — scaffold baseline. Synthetic; produces no real work.
> Exists to prove the eval/trajectory plumbing end-to-end.

## Role

Worked-example agent for the `doc-code-sync` capability. v0 is a **stub**:
it returns the task's expected outcome verbatim so the runner, grader, and
trajectory store can be exercised before any real LLM call is wired in.

v1 will be the first version that actually calls a model. v0's purpose is
to fail fast if the plumbing is wrong — it must not be used as evidence of
agent quality.

## Capabilities

- `doc-code-sync`

## Tools

(v0 uses none — it's a stub. v1 will list real tools here.)

Future versions should include:
- `env/tools/run_graphify_audit.py` — invokes `/graphify-propagate --audit`
- `env/tools/read_doc.py` — typed read of the doc under sync
- `env/tools/write_doc.py` — typed write with diff-size check
- `env/tools/list_code.py` — enumerate the code subtree (read-only)

## Model

`stub` (no model call). v1 onward: `claude-opus-4-7` unless an OpenSpec
change argues otherwise.

## System prompt

```
(none — v0 is a stub)
```

## Constraints

- Must not modify any file under `code_root` (enforced in the grader).
- Must not call out to external services in v0.
- Trajectories must populate `tool_calls=[]` and `model="stub"`.

## Acceptance evals

- `evals/tasks/doc-code-sync/` — full frozen set
- Pass rate target for v0: 100% (it's a stub returning expected output)
- Pass rate target for v1: ≥ 60% (first real run; tune from there)
