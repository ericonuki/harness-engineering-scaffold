# Environment — the reproducible "where"

> **Rule:** if a run cannot be replayed byte-for-byte from `env/fixtures/`,
> it is not ready for the eval loop.

## Layout

```
env/
├── sandbox/
│   ├── Dockerfile         # the reproducible runtime
│   └── docker-compose.yml # convenience for `docker compose run`
├── tools/                 # narrow typed tools the agent calls
│   ├── README.md
│   └── example_tool.py
├── fixtures/              # recorded tool responses (for replay & golden trajectories)
│   └── README.md
└── seeds.yaml             # determinism config (LLM seed, tool fixture pinning, etc.)
```

## Determinism contract

Three things must hold for a run to count as deterministic:

1. **Model call:** seed and decoding params pinned in `seeds.yaml`. If the
   provider doesn't expose a seed, runs are recorded and replayed from
   `fixtures/llm/<hash>.json` — keyed by hash of (system+messages+tools).

2. **Tool call:** every tool under `env/tools/` consults `seeds.yaml` to
   decide whether to call the real backend or replay from `fixtures/tools/`.
   Default for evals: replay. Default for live runs: real, but recorded.

3. **Wall clock:** tools that read time use `env/clock.py` (introduced in a
   later change) so eval runs can be replayed at the same logical time as
   the original.

## Sandbox

The sandbox is a Docker container with a fixed Python and a known toolset.
Building it is part of `./scripts/bootstrap.ps1`.

```powershell
docker build -t harness-pilot:latest env/sandbox/
docker run --rm -it -v ${PWD}:/work harness-pilot:latest bash
```

## Tool design rules

Read `env/tools/README.md` before adding a tool. The short version:

- Narrow over wide. `read_doc(path)` beats `do_io(verb, args)`.
- Typed inputs and outputs. Pydantic models or dataclasses, not free-form strings.
- Errors are structured: `{"error": "code", "detail": "...", "retryable": bool}`.
- Every tool writes its (input, output, latency, cost) tuple to the trajectory.
- Tools have fixtures or they are not eval-ready.
