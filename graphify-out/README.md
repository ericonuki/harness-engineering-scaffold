# graphify-out

Generated knowledge graph of the project. Populated by invoking
`/graphify` from inside Claude Code in this directory.

## Files produced

| File | Committed? | Purpose |
|---|---|---|
| `graph.json` | no (gitignored) | Binary node/edge graph — large, regenerable |
| `audit.md` | **yes** | Human-readable audit; the durable artifact |
| `embeddings/` | no | Cached vectors — regenerable |
| `cache/` | no | Working state |

## When to refresh

- Day 1, before any agent runs
- After every accepted OpenSpec change
- Nightly (if you set up a scheduled job)
- Before opening a new proposal — to ground the blast-radius declaration

## How it's used in this pilot

- **As the agent's map.** Agents working inside the repo consult the graph
  to understand the structure of what they're acting on.
- **As the grader for `doc-code-sync`.** `graphify-propagate --audit`
  output IS the verdict — zero discrepancies = pass.
- **As drift detection.** Nightly diffs of the audit surface code/doc
  drift before it accumulates.
