# Tasks — 0001-bootstrap-pilot

- [x] Repo layout per `README.md` tree
- [x] `CLAUDE.md` with hard rules
- [x] `openspec/project.md` with success criteria
- [x] `openspec/AGENTS.md` with proposal lifecycle
- [x] `openspec/specs/doc-code-sync/spec.md` worked-example capability
- [x] `evals/run.py` runner + grader for doc-code-sync
- [x] 3 example eval tasks under `evals/tasks/doc-code-sync/`
- [x] `env/sandbox/Dockerfile` deterministic environment
- [x] `env/tools/example_tool.py` typed tool with fixture support
- [x] `env/seeds.yaml` determinism config
- [x] `trajectories/schema.sql` append-only trajectory store
- [x] `agents/pilot-v0.md` versioned agent definition
- [x] `agents/CHANGELOG.md` initialized at v0
- [x] `dashboard/metrics.sql` baseline queries (cost, latency, success, override)
- [x] `scripts/bootstrap.ps1`, `run-evals.ps1`, `refresh-graph.ps1`, `show-metrics.ps1`
- [x] `.claude/settings.json` with reasonable defaults
- [x] `docs/PHILOSOPHY.md`, `docs/PICK-YOUR-TASK.md`

## Acceptance

Run after merge:

```powershell
./scripts/bootstrap.ps1
./scripts/run-evals.ps1 -Capability doc-code-sync -Agent pilot-v0
./scripts/show-metrics.ps1
```

All three exit 0 and produce visible output. If they don't, this change is
not done.
