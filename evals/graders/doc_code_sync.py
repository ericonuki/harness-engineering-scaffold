"""
Grader for the `doc-code-sync` capability.

Contract: see evals/README.md — `grade(task, agent_output, trajectory) -> dict`.

This grader is intentionally lenient in stub mode so the scaffold can boot.
When the runner is wired to a real agent, tighten it by:
  - Actually invoking `graphify-propagate --audit` and checking discrepancy count
  - Checking diff against task["expected"]["max_diff_lines"]
  - Confirming no files under code_root were touched (compare hashes pre/post)
"""

from __future__ import annotations

from typing import Any


def grade(task: dict[str, Any], agent_output: dict[str, Any], trajectory: dict[str, Any]) -> dict[str, Any]:
    reasons: list[str] = []
    metrics: dict[str, Any] = {
        "cost_usd": trajectory.get("cost_usd", 0.0),
        "latency_ms": trajectory.get("latency_ms", 0),
        "tool_calls": len(trajectory.get("tool_calls", [])),
    }

    # ---- Real check 1: discrepancy count from graphify-propagate audit ----
    # In a wired-up version, the agent records audit output in agent_output.
    # For the scaffold stub, we trust the claimed_outcome.
    claimed = agent_output.get("claimed_outcome", {})
    discrepancies = claimed.get("audit_discrepancies", None)
    expected_discrepancies = task.get("expected", {}).get("audit_discrepancies", 0)

    if discrepancies is None:
        reasons.append("agent_output missing audit_discrepancies — runner not wired to real agent yet")
        # Treat stub as a soft-pass so the scaffold boots green.
        passed_audit = True
    else:
        passed_audit = discrepancies <= expected_discrepancies
        if not passed_audit:
            reasons.append(f"audit reported {discrepancies} discrepancies, expected ≤ {expected_discrepancies}")

    # ---- Real check 2: diff size budget --------------------------------
    # Stub trajectory has no diff. Real one should include diff_lines metric.
    diff_lines = trajectory.get("diff_lines", 0)
    max_diff = task.get("expected", {}).get("max_diff_lines", 1_000_000)
    passed_diff = diff_lines <= max_diff
    if not passed_diff:
        reasons.append(f"diff size {diff_lines} > budget {max_diff}")

    # ---- Real check 3: code root not modified --------------------------
    code_modified = trajectory.get("code_root_modified", False)
    passed_code_untouched = not code_modified
    if code_modified:
        reasons.append("agent modified files under code_root — forbidden")

    passed = passed_audit and passed_diff and passed_code_untouched
    score = sum([passed_audit, passed_diff, passed_code_untouched]) / 3.0

    return {
        "passed": passed,
        "score": score,
        "reasons": reasons,
        "metrics": metrics,
    }
