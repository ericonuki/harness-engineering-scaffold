-- Headline metrics for the pilot.
-- Run against trajectories/store.duckdb.
--
-- Each section is independently executable. Pick what you need.

-- ============================================================
-- HEADLINE — pass rate, cost, latency, override per (capability, agent)
-- This is the table that should be on the dashboard wall.
-- ============================================================
SELECT
    capability,
    agent,
    COUNT(*)                                         AS n_tasks,
    SUM(CASE WHEN passed THEN 1 ELSE 0 END)          AS n_passed,
    ROUND(AVG(CASE WHEN passed THEN 1.0 ELSE 0.0 END) * 100, 1) AS pass_rate_pct,
    ROUND(AVG(cost_usd), 4)                          AS mean_cost_usd,
    ROUND(QUANTILE_CONT(cost_usd, 0.95), 4)          AS p95_cost_usd,
    ROUND(AVG(latency_ms))                           AS mean_latency_ms,
    ROUND(QUANTILE_CONT(latency_ms, 0.95))           AS p95_latency_ms,
    ROUND(AVG(CASE WHEN override_applied THEN 1.0 ELSE 0.0 END) * 100, 1) AS override_rate_pct
FROM trajectories
GROUP BY capability, agent
ORDER BY capability, agent;


-- ============================================================
-- TREND — pass rate over time per agent version
-- Bucketed by day so you can see whether you're getting better or worse.
-- ============================================================
SELECT
    DATE_TRUNC('day', started_at) AS day,
    agent,
    COUNT(*)                                         AS n_tasks,
    ROUND(AVG(CASE WHEN passed THEN 1.0 ELSE 0.0 END) * 100, 1) AS pass_rate_pct
FROM trajectories
GROUP BY 1, 2
ORDER BY 1, 2;


-- ============================================================
-- FAILURE MODES — top failure reasons per capability
-- Reasons are JSON arrays; we unnest and count.
-- ============================================================
WITH expanded AS (
    SELECT
        capability,
        agent,
        UNNEST(json_extract_string(reasons, '$[*]')) AS reason
    FROM trajectories
    WHERE NOT passed
)
SELECT capability, agent, reason, COUNT(*) AS n
FROM expanded
GROUP BY 1, 2, 3
ORDER BY n DESC
LIMIT 25;


-- ============================================================
-- REGRESSIONS — tasks that v(N-1) passed but vN failed
-- Run after every agent version bump.
-- ============================================================
WITH last_two AS (
    SELECT
        agent,
        DENSE_RANK() OVER (ORDER BY agent DESC) AS rank_from_latest
    FROM trajectories
    GROUP BY agent
),
latest_agent     AS (SELECT agent FROM last_two WHERE rank_from_latest = 1),
prior_agent      AS (SELECT agent FROM last_two WHERE rank_from_latest = 2)
SELECT
    t1.capability,
    t1.task_id,
    t2.passed AS prior_passed,
    t1.passed AS latest_passed
FROM trajectories t1
JOIN trajectories t2 USING (capability, task_id)
WHERE t1.agent = (SELECT agent FROM latest_agent)
  AND t2.agent = (SELECT agent FROM prior_agent)
  AND t2.passed = TRUE
  AND t1.passed = FALSE;


-- ============================================================
-- COST EXPLORER — what's expensive?
-- ============================================================
SELECT
    capability,
    agent,
    task_id,
    cost_usd,
    latency_ms,
    tool_calls_n
FROM trajectories
ORDER BY cost_usd DESC
LIMIT 20;


-- ============================================================
-- COMPLETENESS — did every run produce a row for every task?
-- If counts here don't match expectations, the runner is broken.
-- ============================================================
SELECT
    run_id,
    capability,
    agent,
    COUNT(*) AS rows_written,
    MIN(started_at) AS run_started
FROM trajectories
GROUP BY 1, 2, 3
ORDER BY run_started DESC
LIMIT 20;
