---
name: brainstorming
description: "Use before building anything with more than one reasonable shape - a feature, a document, a decision, a change in behavior - and when the user opens an overview or starts a part of one. Explores intent, requirements and trade-offs one question at a time, then writes a spec for approval. Not for small, unambiguous changes."
---

# Brainstorming Ideas Into Designs

Turn an idea into a design the user has approved, by asking questions and then
writing a spec.

**Until the user has approved a design, build nothing:** no code, no
scaffolding, no implementation skill. Small and unambiguous asks don't belong
here; the session bootstrap's triage has them just done. A precise ticket is not
an approved design. It settles what to build, not how, at what cost, or what it
breaks, so it makes the questions easier to answer without replacing them.

## Steps

Take these in order. Steps 2, 3 and 5 each end with the user answering a
question; announcing your choice does not count.

1. **Explore the context.** Read the relevant files, docs and recent commits.
2. **Ask clarifying questions**, one per message, about purpose, constraints and
   what success looks like. Prefer multiple choice.
   - If the request has several parts that each need their own design, ask that
     first: one design, or an overview now with each part designed later? Never
     switch to an overview unasked.
   - A question that needs explaining first is asked in plain text at the end of
     the explanation, not in a dialog, which would hide it.
   - When the question is about how something looks, show it with whatever the
     session has for rendering a page or an image.
3. **Propose two or three approaches** with their trade-offs, leading with the
   one you recommend and why. Leave out features nobody asked for.
4. **Write the spec** (below).
5. **Ask for review and mode in one question.** One `AskUserQuestion` call with
   the bootstrap's four modes, and a question line that names the spec:

   > "Spec is at `<path>` — which mode? Type changes instead if it needs any."

   Picking a mode approves the spec. If changes come back, make them, re-check
   the spec and ask again. Start nothing before the answer. If there is nothing
   to build, skip the menu: ask the user to review the spec, and suggest what
   could come next.

## The spec

The spec is how the design gets presented: the user approves it once, by reading
the file, not in chat first. Write it by default. If the user says to skip it,
present the design in chat and get approval there.

- Save it to `docs/specs/YYYY-MM-DD-<topic>-design.md` and commit it. It goes
  there even when the repo keeps other documents elsewhere, because a spec filed
  under `docs/plans/` gets read as a plan with its tasks missing. Only an
  explicit user preference overrides this, not a convention you inferred.
- Scale each section to its complexity. For software, cover architecture,
  components, data flow and error handling, plus a short **Testing** section
  naming the test seams: the public interfaces the tests will exercise. There is
  no TDD mandate. For anything else, cover the equivalent.
- Include improvements to existing code only where its problems affect this work.

It opens with this header, so a session that opens it later knows a choice is
owed:

```markdown
# [Topic] — Design

> **To act on this design:** pick a mode — *vibe* (right now, no machinery),
> *review each task* (per-task diffs), *review at the end* (one subagent
> builds, one review at the end), or *plan first* (`writing-plans`, then how it gets built).
> Ask the user which; don't pick for them.
```

Before asking for review, reread it and fix placeholders, contradictions,
requirements that can be read two ways, and scope too large for one plan.

## Overviews

When the user chose an overview, run the same steps at a higher altitude. The
questions settle the goal, the parts and their order, and what holds across all
of them. The overview designs no part: a question that belongs to one part goes
to Deferred, unanswered.

Write it to `docs/specs/YYYY-MM-DD-<topic>-overview.md` with this header instead:

```markdown
# [Topic] — Overview

> **This is an overview, not a design to build from.** Each part below gets
> designed when work on it starts. Starting a part is a new ask: size it,
> recommend brainstorming it or going straight to the build menu, and ask
> which. Only a part the user names gets built straight from here, never
> the whole file.
```

| Section | Holds |
|---|---|
| **Goal** | One paragraph: what the whole effort delivers, and why. |
| **Parts** | Table: # · part · scope (1–2 lines) · depends on · spec. The spec cell stays empty until that part's spec exists, then links to it. |
| **Decisions that hold across parts** | Choices settled here for every part. |
| **Deferred** | Questions left for a part's own brainstorm, each tagged with its part number. |

Reread it as you would a spec, and split any part too big for a single spec.
Commit it. Then ask for review by naming its path in the question below, asked
for the first part. An overview never gets the mode menu.

### Starting a part

When the user opens an overview, or starts a part of one:

1. Read its scope line, what it depends on, the decisions that hold across parts,
   and the Deferred items tagged for it. Say so if a part it depends on has no
   spec yet.
2. Size it. Deferred items, or more than one reasonable shape, mean brainstorm
   it; small and unambiguous means build it.
3. Ask with `AskUserQuestion`, giving your recommendation and its reason:
   - **Brainstorm it** — run the steps above, taking the cross-part decisions as
     given and the part's Deferred items as the first questions.
   - **Build it** — write a short spec for the part, then ask for the mode.
   - **Stop here** — the part starts later, often in a fresh session.

A scope line, a ticket, or a convention about where the part's plan goes does not
settle its design; only its own spec does. Only the user skips this question, by
naming both the part and a skill ("vibe part 3"). Build one part at a time,
never the whole overview.

A part's spec has the normal header plus a line `Part N of [overview](path)`.
Once written, link it in the Parts table and commit. From then on it is an
ordinary spec.
