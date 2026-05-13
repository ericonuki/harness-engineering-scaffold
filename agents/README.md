# Agents — versioned, CHANGELOG'd, comparable

> **Rule:** every behavior-affecting change bumps a version. Trajectories
> across versions must remain comparable on the frozen eval set.

## Versioning

- Agent definitions are markdown files: `pilot-v0.md`, `pilot-v1.md`, …
- Version number bumps on **any** of:
  - Prompt change that could affect output
  - Tool list change (added, removed, signature changed)
  - Model change
  - Capability scope change
- A bump is documented in `CHANGELOG.md` with: rationale, expected eval
  delta, actual eval delta after first run.
- Old versions are **kept**, not deleted. They're the comparison baseline.

## Why versioning matters

If you edit a prompt in place, you've destroyed the ability to compare
"before vs after" cleanly. Trajectories from old runs reference an agent
that no longer exists in that form. The whole fleet-engineering story
depends on being able to roll forward and back deterministically.

Every "small tweak" that doesn't get versioned is a future debugging
nightmare. The discipline is annoying. Do it anyway.

## What an agent file contains

```markdown
# pilot-vN

## Role
<one paragraph: what this agent does>

## Capabilities
- <capability-id>

## Tools
- env/tools/<tool>.py
- ...

## Model
<model-id, e.g. claude-opus-4-7>

## System prompt
<the actual prompt the runner uses>

## Constraints
- <hard rules the agent must obey>

## Acceptance evals
- evals/tasks/<capability>/  (the frozen set this version must hit)
```

## Promoting a version

A version is "promoted" (becomes the default in `scripts/run-evals.ps1`)
when:

1. Its pass rate on the frozen eval set is ≥ the previous version's, and
2. Its p95 cost and latency are not materially worse, and
3. CHANGELOG.md documents the comparison.

There is no "fast track." If a v(N+1) regresses on any frozen task and
the regression isn't explicitly accepted in the CHANGELOG entry, it
doesn't ship.
