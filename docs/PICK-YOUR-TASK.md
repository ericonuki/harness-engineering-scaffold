# Pick your task class

The single highest-leverage decision in this pilot. Everything else
follows from it.

## Criteria for a good pilot task class

A task class is **good** for the pilot if all of these are true:

| Criterion | Why it matters |
|---|---|
| Has a hard, machine-checkable success signal | Otherwise "did it work?" is opinion |
| Bounded inputs and outputs | Otherwise eval cases blow up |
| Replayable | Otherwise determinism is impossible |
| Reversible | Otherwise a bug = an incident |
| Recurring (you'd run it daily or weekly at scale) | Otherwise fleet thinking doesn't apply |
| Cheap per task (sub-dollar) | Otherwise iteration is slow |
| Useful even at low success rate | Otherwise pilot has no business case |

A task class is **bad** if any of these are true:

- The grader is "a human reads it and decides"
- The output is open-ended (essay, design doc, "good code")
- It needs multi-day context that doesn't fit in a sandbox
- Failure has unbounded downside (delete prod, send email to customers)
- It only happens occasionally (no fleet leverage)

## Strong candidates

### Doc-code sync *(scaffolded example)*
- Grader: `graphify-propagate --audit` discrepancies = 0
- Pros: Natively uses graphify; reversible; obvious utility
- Cons: Bounded value — doesn't unlock new capability, only maintains hygiene

### Test-flake triage
- Grader: agent's classification matches human label on N frozen flakes
- Pros: High-volume real problem; structured inputs (logs, retries); replayable
- Cons: Requires a corpus of historical flakes labeled by humans

### Dependency upgrade PRs
- Grader: tests pass; lockfile changes only; reviewer doesn't override
- Pros: Recurring; structured; reversible
- Cons: Some upgrades require code changes (raises grader complexity)

### Log root-cause clustering
- Grader: clusters match human-labeled clusters on frozen incidents
- Pros: Bounded I/O; replayable; valuable signal
- Cons: Subjective at the edges; needs labeled history

### SQL-from-NL on a fixed schema
- Grader: query result-set equality vs gold SQL
- Pros: Bulletproof grader; high recurrence; clearly bounded
- Cons: Limited to one schema; less general

### Ticket triage / labeling
- Grader: agent labels match human labels on frozen tickets
- Pros: Cheap; immediate utility; structured outputs
- Cons: Labels drift over time; need fresh ground truth

## Weak candidates (don't pick for a pilot)

- "Build a feature" — too open-ended
- "Review my PR" — grader is human opinion
- "Write the docs" — quality grader is hard
- "Plan an architecture" — single-shot, no fleet
- "Fix this specific bug" — N=1, not a class

## Decision rubric

For each candidate, fill in:

| Question | Answer |
|---|---|
| What is the grader, in one sentence? | … |
| What does a single eval task look like? (inputs/outputs) | … |
| How many frozen tasks can I assemble in week 1? | … |
| What is the worst-case cost of a wrong output? | … |
| At success-rate S = 60%, is this still useful? | … |
| What metric on the company dashboard moves if this works? | … |

If any answer is "I don't know" or "nothing", strike the candidate.
If two candidates remain tied, pick the **simpler grader**. You can
trade up to a harder task later; you can't trade down on a flaky grader.

## After you pick

1. Open `openspec/changes/0002-<your-task-class>/proposal.md` from the
   template in `openspec/AGENTS.md`.
2. Replace `openspec/specs/doc-code-sync/spec.md` with your real spec.
3. Replace `evals/tasks/doc-code-sync/` with your real task set.
4. Replace `evals/graders/doc_code_sync.py` with your real grader.
5. Bump `agents/pilot-v0.md` to `pilot-v1.md` with real model + tools.
6. Run evals. Get a baseline number. **Stop and write it down before
   tuning anything.**
