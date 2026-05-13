# OpenSpec — instructions for AI agents

> Read this file before touching anything under `openspec/`.

## The contract

OpenSpec separates **what we have agreed to build** (`specs/`) from **what is
currently being proposed** (`changes/`). The split is load-bearing.

```
openspec/
├── project.md                       # north star + scope (this directory's README)
├── AGENTS.md                        # YOU ARE HERE
├── specs/                           # accepted capabilities — the truth
│   └── <capability>/spec.md
└── changes/                         # active proposals — the front
    └── <change-id>/
        ├── proposal.md              # why & what
        ├── tasks.md                 # implementation checklist
        ├── design.md                # design decisions (optional)
        └── specs/<capability>/
            └── spec.md              # the delta against current specs/
```

## Hard rules for AI agents

1. **Never edit `openspec/specs/` directly.** Specs are only modified through
   an accepted change in `openspec/changes/`, which is then archived.

2. **Every implementation task must reference a change ID.** If asked to
   implement something without one, stop and produce a proposal first.

3. **Every change adds or modifies eval cases** under `evals/tasks/<capability>/`.
   A proposal without eval impact is incomplete.

4. **One change per concern.** Don't bundle. A bundled change blocks itself
   on review and produces unreplayable trajectories.

## Lifecycle of a change

```
draft → reviewed → accepted → implementing → validated → archived
```

| Step | Trigger | Skill | Output |
|---|---|---|---|
| draft | new capability or modification needed | `/spec` | `changes/<id>/proposal.md` + `tasks.md` |
| reviewed | proposal looks complete | `/spec-review` | review comments in `changes/<id>/review.md` |
| accepted | reviewer signs off | human | proposal merged to main |
| implementing | tasks executed | `/work` | code + trajectory + updated eval cases |
| validated | evals + `/review` pass | `/review` or `/multimodel-review` | green CI |
| archived | spec delta merged into `specs/` | human or script | `changes/<id>/` moved to `changes/archive/` |

## Authoring a proposal — template

Use this exact skeleton (`changes/<change-id>/proposal.md`):

```markdown
# <change-id>: <one-line title>

## Why
<1–3 paragraphs. What gap or problem does this close? What did the trajectory
data show that made this necessary?>

## What changes
- Adds capability `<name>` / Modifies `<name>` / Retires `<name>`
- New tools: <list, or "none">
- New eval cases: <count and themes>
- New environment requirements: <list, or "none">

## Blast radius (graphify nodes)
<paste from `graphify-propagate --audit` — which nodes does this touch?>

## Success measure
<a number that will move, with the starting baseline and the target>

## Risks
<honest list. "None" is usually wrong.>
```

## Validation

Before marking a proposal "reviewed", an agent must verify:

- [ ] `tasks.md` exists with checkboxed steps
- [ ] Eval cases listed match new files under `evals/tasks/<capability>/`
- [ ] Blast radius lists graphify node IDs, not vague areas
- [ ] Success measure is a number, not a quality adjective
- [ ] No file under `openspec/specs/` was modified directly

If `openspec` CLI is installed: `openspec validate <change-id>` runs all of
the above mechanically. Prefer that.
