# Capability: `doc-code-sync`

> **Status:** accepted (worked-example capability — replace with your real task class)
> **Owner:** TBD
> **First accepted:** scaffold initialization

## Purpose

Given a designated documentation file and the code subtree it describes, keep
the doc accurate to the code. The agent detects drift via graphify-propagate
audit mode and proposes edits that close the gap.

## Behavior

1. **Input:**
   - `doc_path`: relative path to a markdown doc under version control
   - `code_root`: relative path to the code subtree it describes
   - `commit_sha`: the code state to align the doc to

2. **Output:**
   - A diff to `doc_path` such that `graphify-propagate --audit
     --doc doc_path --code code_root` returns zero discrepancies.
   - A `changes/<id>/proposal.md` if the drift is large enough to warrant a
     spec-level discussion (threshold defined in `evals/graders/doc-code-sync.py`).

3. **Constraints:**
   - The agent must NOT modify code under `code_root`.
   - The agent must preserve all existing wikilinks and anchors.
   - Doc changes affecting >20% of lines escalate to human review.

## Eval grader

`evals/graders/doc_code_sync.py` — compares post-run audit output to expected
empty set. A task passes iff:
- Audit reports zero discrepancies
- No code under `code_root` was touched
- Diff size ≤ task's `max_diff_lines` budget

## Cost / latency budget

- p95 cost ≤ $0.25/task
- p95 latency ≤ 60s
- Override rate ≤ 15% on the frozen eval set

## Non-goals

- Writing *new* docs from scratch
- Multi-file doc sets (one doc per task — chain them externally if needed)
- Code generation or refactoring
