# Fixtures

Recorded responses for deterministic replay. Two subdirectories:

- `llm/<hash>.json` — recorded model responses keyed by hash of
  (system + messages + tools).
- `tools/<tool>/<hash>.json` — recorded tool outputs keyed by hash of input.

## Capture flow

```powershell
# Run a task once in record mode to populate fixtures
$env:PILOT_REPLAY_MODE = "record"
python evals/run.py --capability doc-code-sync --agent pilot-v0 --tasks task-001

# Then verify replay works
$env:PILOT_REPLAY_MODE = "replay"
python evals/run.py --capability doc-code-sync --agent pilot-v0 --tasks task-001
```

Both runs should produce the same trajectory row (modulo timestamps).

## Commit policy

- Fixtures **are** committed. They're the ground truth for eval replay.
- Treat fixture changes like API contract changes: review them carefully.
- A diff to a fixture without an OpenSpec change is suspicious.
