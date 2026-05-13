# Evals — the verdict layer

> **Rule:** A capability without a frozen eval set is not real.

## Layout

```
evals/
├── run.py              # the runner: invokes an agent against tasks, calls grader
├── tasks/
│   └── <capability>/
│       ├── task-001.json
│       ├── task-002.json
│       └── ...
├── graders/
│   └── <capability>.py # graders are Python so they can call subprocess (graphify, etc.)
├── fixtures/           # gold outputs / replay data per task (gitignored if large)
└── runs/
    ├── latest.json     # last run's summary, committed for diffing
    └── archive/        # older summaries, kept for trend analysis
```

## Task file format

Every task is a single JSON file:

```json
{
  "task_id": "doc-code-sync-001",
  "capability": "doc-code-sync",
  "inputs": {
    "doc_path": "fixtures/sample-repo/README.md",
    "code_root": "fixtures/sample-repo/src/",
    "commit_sha": "abc123"
  },
  "expected": {
    "audit_discrepancies": 0,
    "max_diff_lines": 40
  },
  "metadata": {
    "added_in_change": "0001-bootstrap-pilot",
    "difficulty": "easy",
    "labels": ["happy-path"]
  }
}
```

## Adding a task

1. The task must trace back to an accepted OpenSpec proposal (or an active
   one being implemented).
2. Add the JSON file under `evals/tasks/<capability>/`.
3. Reference the task in the proposal's `tasks.md`.
4. Run the eval locally before committing — the grader must succeed on the
   "expected" output, otherwise the grader is wrong.

## Running

```powershell
./scripts/run-evals.ps1 -Capability doc-code-sync -Agent pilot-v0
```

Internally calls `python evals/run.py --capability doc-code-sync --agent pilot-v0`.

Run output:
- One row per task appended to `trajectories/store.duckdb`.
- Summary written to `evals/runs/latest.json` and `evals/runs/archive/<ISO>.json`.
- Exit code 0 iff success rate ≥ capability's documented threshold.

## What a grader must do

Every grader is a Python module under `graders/<capability>.py` that exports:

```python
def grade(task: dict, agent_output: dict, trajectory: dict) -> dict:
    """
    Returns:
      {
        "passed": bool,
        "score": float,           # 0.0 to 1.0
        "reasons": [str, ...],    # human-readable failure causes
        "metrics": {              # numeric facts to log
          "cost_usd": float,
          "latency_ms": int,
          "tool_calls": int,
          ...
        }
      }
    """
```

Graders are pure functions of `(task, agent_output, trajectory)`. They must
not call the agent again, must not write to the trajectory store (the runner
does that), and must be deterministic.
