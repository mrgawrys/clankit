---
name: writing-plans
description: "Use when a design is approved and the work has to cross a context boundary - a fresh session, a subagent, or another person. Produces right-sized tasks carrying units, interfaces, constraints and acceptance bars. Not a transcript of the code."
---

# Writing Plans

Write for a capable implementer who cannot see what you can see. They write good
code and good tests. What they cannot do is guess the decisions already made, the
names their neighbours will call, or the exact values the spec pinned down. Give
them those and leave the implementation to them.

Save the plan to `docs/plans/YYYY-MM-DD-<feature-name>.md`, unless the user
prefers another place.

## Scope

- Only *plan first* and `/autopilot` need a plan file; the other modes build
  straight from the spec. Being invoked directly means the user wants the file,
  so write it. It does not say how the build gets gated; ask that at the end.
- If the spec covers several independent subsystems, suggest one plan for each.
  Each should produce working, testable software on its own.
- Handed an overview (`*-overview.md`), plan one part, and only when the user
  invoked this skill and named the part. Otherwise don't plan: follow "Starting
  a part" in `brainstorming`.

## The repo pass

A plan's value over the spec is what you learn by opening the repo. Before
drawing tasks, read the files the work touches and the neighbours it imitates.
Two kinds of fact belong in the plan:

- **Anchors** — the existing idiom to copy (`file:line`), the helper that already
  exists, the seam a test double goes through. Verify them by reading.
- **Traps** — anything shaped "the implementer will assume X; it's actually Y".
  Each one names a plausible wrong implementation and blocks it.

A plan with no fact that required opening the repo is the spec reorganized. Go
back.

## Hard decisions

The repo pass turns up forks the spec left open. Writing your pick into the plan
makes it look decided to everyone downstream. When one of the `advisor` skill's
triggers holds, invoke that skill before the choice reaches a task. Record the
ruling as a Constraint on the task it governs, marked
`advisor ruling, <confidence>`, with its reason. The marker is how a later reader
tells the advisor's rulings from the plan's other Constraints.

## Tasks

A task is the smallest unit that carries its own test cycle and that a reviewer
could reject while approving its neighbour. Fold setup, configuration and docs
into the task that needs them. Each task ends with a testable deliverable and a
commit; prefer more, smaller commits.

**Done when** asks for the check the work admits:

- **Code in a repo with tests** → tests, in the repo's idiom.
- **Hard to verify by test** (UI, visual output, external systems) → a named
  verification: the command to run, what to look at, what "right" looks like.
- **Prose, skills, config** → check the behavior or read it back. No tests:
  asserting that a file contains a string proves nothing about behavior.

Name decisions exactly: which errors, which validations, which edges. "Sliding
window, not fixed" is complete; "handle the window correctly" is not. Include a
code block only when you can name what breaks without it, such as a state
machine's transition table, an exact SQL shape or a byte layout.

## Plan format

Every plan starts with this header:

```markdown
# [Feature Name] Implementation Plan

> **To execute this plan:** use the `executing-plans` skill. It reviews the plan,
> then asks how you want it built — review at the end (delegated: one subagent
> builds it all, an independent review at the end), or review each task
> (inline: a diff per task for you to approve).

**Goal:** [One sentence describing what this builds]

**Architecture:** [2-3 sentences about approach]

**Tech Stack:** [Key technologies/libraries]

## Global Constraints

[The spec's project-wide requirements — version floors, dependency limits,
naming and copy rules, platform requirements — one line each, with exact
values copied verbatim from the spec. Every task's requirements implicitly
include this section.]

## Review Focus

[Up to five inputs or failure modes the spec implies but never names, most
likely to bite first — one line each: the input or condition, and what a
reasonable person using this would expect to happen. Each line is also
written into the Done when of the task that owns the code. "None found" if
you looked and found none.]

---
```

Each task follows this shape:

````markdown
### Task N: [Name]

**Units** — what this creates or changes, one line each: name plus what it's
responsible for. A module, a class, a function, a hook: whatever fits.

**Interacts** — how those units talk to each other and to existing code.

**Signatures** — exact names and types later tasks depend on, verbatim.

**Constraints** — exact values, design decisions that are easy to get wrong,
and traps. Give the reason when it decides cases you didn't enumerate.

**Seams** — the public interfaces this task's tests exercise, from the spec's
Testing section. Omit when the check is a verification run.

**Done when** — the acceptance bar, and how it gets checked.
````

For example:

````markdown
### Task 3: Rate limiter

**Units:** `Limiter` — decides whether a key may proceed right now.
**Interacts:** the request middleware calls it once per inbound request;
nothing else touches it.
**Signatures:** `class Limiter { constructor(o: {max: number, windowMs: number}); allow(key: string): boolean }`
**Constraints:** sliding window, not fixed — a fixed window lets 2× through at
the boundary. Keys are tenant ids and unbounded, so entries must be evicted.
**Seams:** `Limiter.allow` — drive it directly, not through the middleware.
**Done when:** over-limit requests rejected, the window slides, eviction covered.
Tests in the repo's idiom. Commit.
````

## Check it against the spec

Do this yourself, and fix what you find in place:

1. Every requirement in the spec has a task, and names match across tasks.
2. For each task, ask what the implementer would work out wrongly. Each answer
   is a trap line. Drop what they could derive alone.
3. Look for inputs the spec implies but no Done when covers: the empty file, the
   second concurrent caller, the value one past the limit. The spec's silence is
   not permission to break. These fill Review Focus.

## Handoff

Under *autopilot* the plan goes straight to the build and nobody is asked.
Otherwise end with one `AskUserQuestion` call, recommending one answer and
saying why:

| Answer | What happens |
|---|---|
| **Review at the end** | `executing-plans` delegated from the plan — one subagent builds it all, an independent review at the end, no gates; report when done |
| **Review each task** | `executing-plans` inline — a diff per task, the user approves each and is the reviewer |
| **Hand it off** | stop here — the plan is the deliverable |

Don't assume the plan was written to be handed over: picking that silently leaves
the user waiting for a build nobody started.
