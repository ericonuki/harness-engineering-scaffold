# Tools — narrow, typed, recorded

> **Rule:** if a tool can't be replayed from `env/fixtures/tools/`, it isn't
> eval-ready.

## Design rules

1. **Narrow over wide.** `read_doc(path) -> Doc` beats `do_io(verb, args)`.
   The model should be choosing *which* operation, not *how* to construct one.

2. **Typed in, typed out.** Pydantic models or dataclasses. Free-form
   `str -> str` tools should be the last resort, not the default.

3. **Structured errors.**
   ```python
   {"error": "code", "detail": "human-readable", "retryable": bool}
   ```
   Never raise exceptions to the agent — return structured failure.

4. **Recorded by default.** Every tool consults `env/seeds.yaml` to decide:
   - `live`: hit the real backend, do not record.
   - `record`: hit the real backend, write `fixtures/tools/<tool>/<hash>.json`.
   - `replay`: read from fixture, fail loudly if missing.
   Default for evals is `replay`. Default for live development is `record`.

5. **Idempotent where possible.** Side-effectful tools must declare it in
   their docstring so the runner can require a fixture for replay.

6. **One tool per file.** Discoverability over DRY at this layer.

## Adding a tool

1. Open an OpenSpec change. List the tool under "New tools" in the proposal.
2. Implement it as `env/tools/<name>.py` with a Pydantic input/output model.
3. Record fixtures by running once with `PILOT_REPLAY_MODE=record`.
4. Add at least one eval task that exercises the tool.
5. Verify the eval passes in `replay` mode.

## The example tool

`example_tool.py` — a no-op that demonstrates the shape. Read it before
adding a real tool.
