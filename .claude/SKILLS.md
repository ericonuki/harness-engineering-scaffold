# Skills discipline for this pilot

> Skills come from the user's global Claude Code install — this file
> documents **which ones to use and when**, not how to install them.

## In scope (use freely)

| Skill | When | Notes |
|---|---|---|
| `/graphify` | Day 1; nightly; after structural changes | Output committed under `graphify-out/audit.md` |
| `/graphify-propagate` | Every OpenSpec change (audit mode) | The output IS the doc-code-sync grader |
| `/spec` | Drafting an OpenSpec proposal | Writes to `openspec/changes/<id>/proposal.md` only |
| `/spec-review` | Before accepting any proposal | Adversarial; expects pushback |
| `/spec-tweaker` | After `/spec-review` returns findings | Don't apply review feedback by hand |
| `/work` | Implementing an accepted change | Refuses if no spec exists — that's correct |
| `/review` | Pre-merge gate for normal changes | Solo or team-scope by complexity |
| `/multimodel-review` | Pre-merge gate for irreversible changes | Reserve the cost for things that matter |
| `/evolve` | Week 6+ only | Needs trajectory baseline first |

## Out of scope (do not reach for in the pilot)

| Skill | Why excluded |
|---|---|
| `/find-bugs` | Pilot scope discipline; bug-hunting comes after baseline |
| `/refactor` | No tech debt to clean — repo is days old |
| `/simplify` | Same as above |
| `/cypress`, `/cypress-testing` | No browser surface in scope |
| `/estimate` | One task class, no estimate ceremony |
| `/standup` | Pilot doesn't have a daily reporting loop yet |
| `/pr-check` | No PRs until v1 produces real output |
| `/debug` | Use trajectory queries first; reach for debug only if those fail |
| `/test`, `/cypress` | Tests come via grader + eval cases, not unit tests |
| `/refactor`, `/init` | Repo already scaffolded |

## The escalation pattern

When something is unclear, the order is:

1. Read `CLAUDE.md` and `openspec/AGENTS.md`.
2. Read the relevant `README.md` in the directory you're acting on.
3. Query `trajectories/store.duckdb` — has this been seen before?
4. Open an OpenSpec proposal to discuss the change.
5. **Only then** consider invoking a skill to act.

Skills are *executors of decided intent*, not *deciders*. The intent lives
in OpenSpec.

## When a new skill becomes useful

When trajectory data shows a recurring failure mode that no current skill
addresses, that's the trigger to either:

- Build a tool under `env/tools/` (preferred), or
- Reach for a more specialized skill (e.g., `/find-bugs` if bugs are the
  failure class), or
- Propose a new agent version with different tools.

In that order.
