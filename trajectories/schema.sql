-- Trajectory store schema.
--
-- One row per (run, task) pair. Append-only — never UPDATE or DELETE
-- in production runs. Audit retroactively via SQL views in dashboard/.
--
-- DuckDB-flavored DDL. SQLite-compatible with minor changes.

CREATE TABLE IF NOT EXISTS trajectories (
    -- Identity
    run_id            VARCHAR  NOT NULL,           -- one UUID per `python evals/run.py` invocation
    task_id           VARCHAR  NOT NULL,           -- matches evals/tasks/<capability>/<task_id>.json
    capability        VARCHAR  NOT NULL,
    agent             VARCHAR  NOT NULL,           -- e.g. "pilot-v0"

    -- Timing
    started_at        TIMESTAMP NOT NULL,
    ended_at          TIMESTAMP NOT NULL,
    latency_ms        INTEGER  NOT NULL,

    -- Cost
    cost_usd          DOUBLE   NOT NULL DEFAULT 0.0,

    -- Behavior
    tool_calls_n      INTEGER  NOT NULL DEFAULT 0,

    -- Verdict
    passed            BOOLEAN  NOT NULL,
    score             DOUBLE   NOT NULL,
    reasons           VARCHAR,                     -- JSON array of strings

    -- Payloads (JSON-encoded for ad-hoc querying via json_extract)
    agent_output      VARCHAR,
    trajectory_meta   VARCHAR,
    task_inputs       VARCHAR,

    -- Human review (filled in later via UPDATE — this is the ONE exception to append-only)
    override_applied  BOOLEAN  DEFAULT FALSE,
    override_reason   VARCHAR,
    override_at       TIMESTAMP,

    PRIMARY KEY (run_id, task_id)
);

CREATE INDEX IF NOT EXISTS idx_trajectories_capability ON trajectories(capability);
CREATE INDEX IF NOT EXISTS idx_trajectories_agent      ON trajectories(agent);
CREATE INDEX IF NOT EXISTS idx_trajectories_started_at ON trajectories(started_at);
CREATE INDEX IF NOT EXISTS idx_trajectories_passed     ON trajectories(passed);
