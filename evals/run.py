#!/usr/bin/env python3
"""
Eval runner: invokes an agent against a frozen task set, calls the grader,
and writes trajectory rows.

Usage:
    python evals/run.py --capability doc-code-sync --agent pilot-v0
    python evals/run.py --capability doc-code-sync --agent pilot-v0 --tasks task-001 task-002

This is a deliberately simple runner. It is not a framework. When you
outgrow it, replace it — but only after evals on the existing runner are
green and the replacement is also green.
"""

from __future__ import annotations

import argparse
import importlib.util
import json
import pathlib
import sys
import time
import uuid
from datetime import datetime, timezone
from typing import Any

REPO_ROOT = pathlib.Path(__file__).resolve().parent.parent
EVALS_DIR = REPO_ROOT / "evals"
TRAJ_DIR = REPO_ROOT / "trajectories"
AGENTS_DIR = REPO_ROOT / "agents"


def load_grader(capability: str):
    grader_path = EVALS_DIR / "graders" / f"{capability.replace('-', '_')}.py"
    if not grader_path.exists():
        raise FileNotFoundError(f"No grader at {grader_path}")
    spec = importlib.util.spec_from_file_location("grader", grader_path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)  # type: ignore[union-attr]
    return module.grade


def load_tasks(capability: str, only: list[str] | None) -> list[dict[str, Any]]:
    task_dir = EVALS_DIR / "tasks" / capability
    if not task_dir.exists():
        raise FileNotFoundError(f"No tasks directory at {task_dir}")
    tasks = []
    for f in sorted(task_dir.glob("*.json")):
        if only and f.stem not in only:
            continue
        tasks.append(json.loads(f.read_text(encoding="utf-8")))
    if not tasks:
        raise RuntimeError(f"No tasks matched under {task_dir}")
    return tasks


def run_agent(agent: str, task: dict[str, Any]) -> tuple[dict[str, Any], dict[str, Any]]:
    """
    Invoke the named agent against the task.

    Returns (agent_output, trajectory_meta).

    NOTE: This stub returns a synthetic success so the scaffold can boot.
    Replace with a real invocation (Claude Code SDK, subprocess to `claude -p`,
    or your chosen runtime) before doing actual work. The agent definition
    lives at agents/<agent>.md and should drive what you call here.
    """
    started = time.time()
    # === REPLACE THIS BLOCK with real agent invocation =====================
    agent_def = (AGENTS_DIR / f"{agent}.md").read_text(encoding="utf-8")
    # Synthetic "agent" that just echoes the expected outcome — proves the
    # plumbing works, fails to prove anything else. This is what you replace.
    agent_output = {
        "stub": True,
        "agent": agent,
        "agent_def_hash": str(hash(agent_def))[-12:],
        "claimed_outcome": task.get("expected", {}),
    }
    # =======================================================================
    latency_ms = int((time.time() - started) * 1000)
    trajectory_meta = {
        "tool_calls": [],
        "cost_usd": 0.0,
        "latency_ms": latency_ms,
        "model": "stub",
    }
    return agent_output, trajectory_meta


def write_trajectory_row(row: dict[str, Any]) -> None:
    """
    Append a row to the trajectory store. Uses DuckDB if available,
    otherwise falls back to JSONL so the runner is dependency-light.
    """
    try:
        import duckdb  # type: ignore
    except ImportError:
        # Fallback: append JSONL
        jsonl = TRAJ_DIR / "store.jsonl"
        jsonl.parent.mkdir(parents=True, exist_ok=True)
        with jsonl.open("a", encoding="utf-8") as fh:
            fh.write(json.dumps(row, default=str) + "\n")
        return

    db_path = TRAJ_DIR / "store.duckdb"
    db_path.parent.mkdir(parents=True, exist_ok=True)
    schema_sql = (TRAJ_DIR / "schema.sql").read_text(encoding="utf-8")
    con = duckdb.connect(str(db_path))
    try:
        con.execute(schema_sql)
        con.execute(
            """
            INSERT INTO trajectories
                (run_id, task_id, capability, agent, started_at, ended_at,
                 cost_usd, latency_ms, tool_calls_n, passed, score,
                 reasons, agent_output, trajectory_meta, task_inputs)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            """,
            [
                row["run_id"],
                row["task_id"],
                row["capability"],
                row["agent"],
                row["started_at"],
                row["ended_at"],
                row["cost_usd"],
                row["latency_ms"],
                row["tool_calls_n"],
                row["passed"],
                row["score"],
                json.dumps(row["reasons"]),
                json.dumps(row["agent_output"], default=str),
                json.dumps(row["trajectory_meta"], default=str),
                json.dumps(row["task_inputs"], default=str),
            ],
        )
    finally:
        con.close()


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--capability", required=True)
    parser.add_argument("--agent", required=True)
    parser.add_argument("--tasks", nargs="*", default=None,
                        help="Optional list of task stems to run; defaults to all")
    parser.add_argument("--min-pass-rate", type=float, default=0.0,
                        help="Exit non-zero if pass rate below this threshold")
    args = parser.parse_args()

    grader = load_grader(args.capability)
    tasks = load_tasks(args.capability, args.tasks)
    run_id = str(uuid.uuid4())

    results: list[dict[str, Any]] = []
    print(f"# Run {run_id}  capability={args.capability}  agent={args.agent}  tasks={len(tasks)}")

    for task in tasks:
        started_at = datetime.now(timezone.utc).isoformat()
        agent_output, traj_meta = run_agent(args.agent, task)
        ended_at = datetime.now(timezone.utc).isoformat()

        verdict = grader(task, agent_output, traj_meta)

        row = {
            "run_id": run_id,
            "task_id": task["task_id"],
            "capability": args.capability,
            "agent": args.agent,
            "started_at": started_at,
            "ended_at": ended_at,
            "cost_usd": traj_meta.get("cost_usd", 0.0),
            "latency_ms": traj_meta.get("latency_ms", 0),
            "tool_calls_n": len(traj_meta.get("tool_calls", [])),
            "passed": bool(verdict["passed"]),
            "score": float(verdict["score"]),
            "reasons": verdict.get("reasons", []),
            "agent_output": agent_output,
            "trajectory_meta": traj_meta,
            "task_inputs": task.get("inputs", {}),
        }
        write_trajectory_row(row)
        results.append(row)

        mark = "PASS" if row["passed"] else "FAIL"
        print(f"  {mark} {task['task_id']}  score={row['score']:.2f}  latency={row['latency_ms']}ms")

    passed = sum(1 for r in results if r["passed"])
    pass_rate = passed / len(results) if results else 0.0
    summary = {
        "run_id": run_id,
        "capability": args.capability,
        "agent": args.agent,
        "n_tasks": len(results),
        "n_passed": passed,
        "pass_rate": pass_rate,
        "total_cost_usd": sum(r["cost_usd"] for r in results),
        "p95_latency_ms": sorted(r["latency_ms"] for r in results)[max(0, int(len(results) * 0.95) - 1)] if results else 0,
        "timestamp": datetime.now(timezone.utc).isoformat(),
    }

    runs_dir = EVALS_DIR / "runs"
    runs_dir.mkdir(exist_ok=True)
    (runs_dir / "latest.json").write_text(json.dumps(summary, indent=2), encoding="utf-8")
    archive_dir = runs_dir / "archive"
    archive_dir.mkdir(exist_ok=True)
    (archive_dir / f"{summary['timestamp'].replace(':', '-')}.json").write_text(
        json.dumps(summary, indent=2), encoding="utf-8"
    )

    print(f"\n# Summary: {passed}/{len(results)} passed ({pass_rate:.1%})")
    if pass_rate < args.min_pass_rate:
        print(f"# FAIL: pass rate {pass_rate:.1%} below threshold {args.min_pass_rate:.1%}")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
