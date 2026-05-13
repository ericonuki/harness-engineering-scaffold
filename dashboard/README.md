# Dashboard

SQL views over `trajectories/store.duckdb`. Run via DuckDB CLI or any client.

The view of the pilot's health is **four numbers per agent version**:

1. **Pass rate** on the frozen eval set
2. **p95 cost-per-task**
3. **p95 latency**
4. **Human override rate**

Everything else is a drill-down from one of those.

## Quick start

```powershell
./scripts/show-metrics.ps1
```

This runs the headline queries from `metrics.sql` and prints them.

## Adding queries

Add to `metrics.sql` as a labeled section. Don't fragment into many files
until the count justifies it (rule of thumb: > 12 queries).

When adding a query, ask: *what decision does this number support?* If
the answer is "I don't know yet," don't add it.
