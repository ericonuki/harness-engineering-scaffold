# Agents CHANGELOG

Newest first. Every entry must answer: **what changed, why, and what the
evals said before vs after.**

---

## pilot-v0 — scaffold initialization

**Date:** project bootstrap
**Author:** scaffold
**Change:** `0001-bootstrap-pilot`

**What:** Initial stub agent. Returns task-expected outcome verbatim.

**Why:** Exercise the runner / grader / trajectory store end-to-end before
investing in real model calls. If v0 doesn't produce a row in
`trajectories/store.duckdb` and a summary in `evals/runs/latest.json`, the
plumbing is broken and no real version will save us.

**Eval delta:**

| Metric | Before | After (v0) |
|---|---|---|
| Pass rate | — | 100% (by construction) |
| p95 latency | — | < 50ms (no I/O) |
| Cost/task | — | $0.00 |

**Honest caveat:** v0 proves nothing about agent quality. The 100% pass
rate is a plumbing test, not an evidence claim. Do not cite this number
in any document that isn't this CHANGELOG.

---

<!-- Add new entries above this line. Template:

## pilot-vN — short title

**Date:** YYYY-MM-DD
**Author:** name
**Change:** <openspec change id>

**What:** one paragraph.

**Why:** what trajectory data motivated this? Cite specific failing task
ids from prior runs.

**Eval delta:**

| Metric | v(N-1) | vN |
|---|---|---|
| Pass rate | x% | y% |
| p95 latency | a ms | b ms |
| Cost/task | $c | $d |
| Override rate | e% | f% |

**Risks accepted:** what regressed on which tasks, and why we're ok with it.

-->
