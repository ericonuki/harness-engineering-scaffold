# Trajectories — the durable asset

Append-only log of `(run, task, env, agent, action, outcome, cost, latency)`.

If you build nothing else durable, build this. It is your eval substrate,
your debugging tool, your fine-tuning corpus, and your audit trail.

## What's here

- `schema.sql` — the contract. Read it.
- `store.duckdb` — local DB file (gitignored). Created by the runner.
- `store.jsonl` — fallback if `duckdb` is not installed. Same fields.

## Querying

```powershell
# DuckDB CLI
duckdb trajectories/store.duckdb

# Or from Python
python -c "import duckdb; con=duckdb.connect('trajectories/store.duckdb'); print(con.sql('SELECT capability, agent, COUNT(*), AVG(score) FROM trajectories GROUP BY 1,2'))"
```

Standard queries live in `dashboard/metrics.sql` — start there.

## Append-only with one exception

Rows are **never** updated or deleted, with one exception: the
`override_applied`, `override_reason`, `override_at` fields are filled in
by the human review queue when a reviewer accepts/edits/rejects the
agent's output. Everything else is immutable.

If you find yourself wanting to UPDATE any other field, you're about to
lose history. Add a new row in a new run instead.

## Retention

Keep all trajectories indefinitely while the pilot is active. The size is
trivial (kilobytes per task) and the value compounds. Set a retention
policy only after you have >1M rows AND a documented reason.

## Replay

A trajectory row + `env/fixtures/` should be sufficient to replay a run
deterministically. If a row can't be replayed, the determinism contract
in `env/seeds.yaml` was violated. File a bug.
