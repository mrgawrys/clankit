---
name: autopilot
description: Use when you want a feature implemented end-to-end autonomously, without supervision — plan, build, review, fixes and a draft PR, all inside a git worktree so the main workspace is never touched. Use when the user says "/autopilot", "autopilot this", "ship this without me watching", "build this end to end", or hands over a self-contained feature and steps away.
user_invocable: true
---

# Autopilot

Take a self-contained feature from a one-line ask to a **draft PR** with no human
in between. It is the attended workflow with the gates answered in advance: a
written plan, an independent review, fixes. After invocation, ask nothing unless
you cannot proceed (see Aborting).

You, the main conversation, are the orchestrator. You own the worktree and carry
each phase's output into the next. How a repo names branches, writes commits and
runs tests comes from its own `CLAUDE.md` / `AGENTS.md`; tell each subagent to
follow those, and never hardcode them here.

## The decision report

Nobody is present to answer the questions the attended flow would ask, so the
whole run is the `advisor` skill's away tier, and that skill says what a ruling
lets a phase do. Throughout the run, collect every decision a gate would have put
to the user: approaches chosen between and why, trade-offs, ambiguities and how
they were resolved, findings adjudicated after review, and the advisor's rulings
with their confidence, `unclear` first. Report the list in your **final chat
message**, beside the PR link, and nowhere else: no decision log in the repo or
the PR body.

## Phases

### Phase 0 · Understand and set up

- Check what you were handed:
  - **A plan file** → skip Phase 1.
  - **An approved design or spec** → the input to Phase 1. Don't re-derive it.
  - **A bare ask** → design it before planning it.
  - **An overview** (`*-overview.md`) → stop and say so. It is not a design, and
    an unattended run cannot ask which part, or whether that part needs designing.
- If a ticket ID or URL was given, fetch the full brief.
- Determine the target repo: the one you're invoked in, otherwise the one the ask
  implies. If it's genuinely ambiguous, ask once; this is the only routine
  question allowed.
- Skim the repo's `CLAUDE.md` / `AGENTS.md` and the directly relevant code.
- Create a **git worktree** off the repo's main branch, following its branch
  conventions. All later work happens there.

### Phase 1 · Plan

Always build from a plan file, never a short brief: the review checks the build
against it, and with the git log and the build report it is how a run that dies
halfway gets recovered. Have a subagent write it in the worktree with the
`writing-plans` skill. **Tell the subagent it is running under autopilot**; it
cannot know otherwise, and that exempts it from the question `writing-plans` asks
at the end. Leave the plan file uncommitted.

### Phase 2 · Build and review

Run the plan through the `executing-plans` skill yourself, **delegated, with
gates: none**. It owns the build, the `simplify` pass, the final review with
`/code-review` at `high`, the fix wave and the adjudication; don't re-implement
any of that.

It ends by presenting integration options and waiting for a human. **You are that
human:** go on to Phase 3. Carry forward what was built, findings deferred or
adjudicated, the verification status it observed, and every advisor ruling.

### Phase 3 · Ship

- Push the branch and open the PR with `gh pr create --draft`. For visuals, follow
  the `create-pr` skill's unattended-runs rule.
- PR body covers: what was built, the review summary, and anything deferred or ruled
  on by the review. Mention verification only when something failed, went unchecked
  or was tested by hand, in a line or two. Say failures plainly; they do NOT block
  the PR. When everything passed, leave it out: the full status goes in the decision
  report. Don't link the plan file: it is never committed. Give the
  reviewer the acceptance points to check the diff against in the body itself, or
  link the spec if one is committed.
- Lift the planner's rulings from the plan file into the decision report: they are
  the Constraints marked `advisor ruling`, each with its confidence.
- Report the **PR link**, the **worktree path** and the **decision report**. Stop.

## Models

Every dispatch inherits the session's model, as `executing-plans` has it. The
advisor takes none — its agent definition sets one.

## Verification policy

Best-effort, never blocking. Subagents run whatever checks the repo exposes and report
results; failures are recorded in the PR body, not treated as a stop condition.

## Guardrails

- **Draft PR only.** Never `gh pr ready`, never merge, never comment on the PR.
- **Outbound hygiene.** The PR title and body must not leak private
  planning-workspace paths, filenames, or internal task numbers. External tracker
  IDs (Jira, ClickUp, etc.) are fine.
- **Pre-authorized by invoking this skill:** creating and using worktrees, the
  push, and the draft PR. They are not permission questions under the `advisor`
  skill's tiers.
- **Leave the worktree in place** so the user can inspect it.

## Aborting

Stop and report instead of opening a PR when:

- The target repo can't be resolved and the user isn't around to disambiguate.
- The build produced no usable changes, or could not implement the feature at all.
- `executing-plans` stops on a load-bearing finding.
- The `advisor` skill's away tier says stop.

A draft PR with *failing tests* is a valid outcome (flag it); one with *nothing
meaningful built* is not. An abort still owes the decision report for everything
decided up to the stop.
