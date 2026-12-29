---
name: executing-plans
description: "Use when a design is ready to build - either a written implementation plan, or an approved spec being built directly. Runs delegated by default - one subagent builds the whole plan, one independent review at the end - or inline when the work is short. Reviews the source critically before starting and stops when blocked rather than guessing."
---

# Executing Plans

Take an approved design and turn it into committed, reviewed work.

## What you were handed

- **A plan file** — use its tasks, Global Constraints and acceptance bars as
  written.
- **A spec, for *review at the end*** — hand it to the builder as it is. The
  builder breaks the work down itself.
- **A spec, for *review each task*** — the tasks are the user's gates, so derive
  them first: size them per the rules in `writing-plans`, give each a "done
  when…", and **show the list for approval before Task 1.** The message is one
  line per task, `<ID>  <verb phrase>`, and nothing else, because a list the user
  has to wade through gets rubber-stamped. The full bodies go to the workspace
  task file (Setup, below), not to `docs/plans/`.
- **An overview** (`*-overview.md`) — build one part, never all of it. Ask which
  part if the user didn't name one, write that part's short spec, link it in the
  overview's Parts table, then treat it as the spec above.
- **Just an ask** — wrong skill. Design it first with `brainstorming`.

Below, "the plan" means whichever of these you hold.

## Gates decide how it runs

| Answer | What it means |
|---|---|
| **Review at the end** | Delegated: one subagent builds the whole plan, an independent review follows, and you report when done |
| **Review each task** | Inline: present each task's diff and wait for approval before moving on. Use a diff-review tool if one is available rather than pasting the diff |

The mode that sent you here usually settled this; *autopilot* means the first
row. **If nothing settled it, ask before Task 1** with one `AskUserQuestion` call
offering these two. That covers a plan handed over, a spec opened cold, and
`/executing-plans` typed directly. If the user ruled out gates without saying
where the work runs, ask only that: delegated, or inline, which suits short plans
and tightly coupled tasks.

With no gates, don't pause to check in. Stop only when you are blocked and cannot
resolve it, when ambiguity prevents progress, or when the work is complete.

## Setup

Work in an isolated workspace, using the harness's worktree tooling. Never start
on a main/master branch without explicit consent.

Run `scripts/plan-workspace PLAN_FILE` with the plan or the spec. It prints this
plan's git-ignored directory, `<repo-root>/.clankit/plans/<plan-basename>/`,
which holds the build report, the review packages, and for a spec built task by
task, `tasks.md` with a `## <ID>` section per task. Never read or write another
plan's directory.

Git log and `<workspace>/build-report.md` are the recovery record. After
compaction, trust them over your own recollection.

**Pre-flight scan.** Read the plan once and note its Global Constraints; in a
spec, they are whatever it pinned down as decided. Look for tasks that contradict
each other or the constraints, and for anything the plan mandates that a reviewer
would call a defect. Before the build starts, present everything you found as one
batched question, each finding beside the plan text it concerns, asking which
governs. If the scan is clean, proceed without comment.

## Models

Subagents inherit the session's model: dispatch the builder without naming one.
A lower tier suits only a mechanical fix wave and the re-review of a small fix
diff. The advisor's model comes from its agent definition.

## The build

Record BASE (`git rev-parse HEAD`), then dispatch one implementer for the whole
plan with [implementer-prompt.md](implementer-prompt.md). Its brief is the path
to the plan or spec, the Global Constraints copied verbatim, and your resolution
of anything the pre-flight scan surfaced.

Handle what it returns:

- **DONE** → Simplify, then Final review.
- **DONE_WITH_CONCERNS** → address concerns about correctness or scope before the
  review; carry observations into it.
- **NEEDS_CONTEXT** → provide what was missing and re-dispatch.
- **BLOCKED** → a context problem gets more context. A reasoning problem gets a
  ruling through the `advisor` skill, and the new brief carries it. A wrong plan
  is the user's call: the `advisor` skill's tiers say who answers. Never
  re-dispatch the same brief unchanged, and never let an implementer guess
  through a plan defect.

### Oversized plans

Never split a plan on your own estimate that it looks big. Only after a builder
returns `BLOCKED` for context, or `DONE_WITH_CONCERNS` naming tasks it did not
reach, dispatch another one from the first task without a commit, with the plan
path and the build report so far. Repeat until the plan is built. Read git log
before every dispatch, because your context can compact in between and
re-dispatching finished work is expensive. The final review still covers the
whole branch once.

## Running inline

After Setup, record BASE. Then, per task: implement it, meet its "Done when" and
commit. When the user reviews each task, wait for their approval of its diff
before the next one. After the last task, go to Final review.

Stop and ask when you hit a blocker, a critical gap in the plan, an instruction
you don't understand, or a verification that fails repeatedly. When one of the
`advisor` skill's own-call triggers holds, ask the advisor before you build on
the choice.

## Simplify

Delegated builds only; the user already shaped inline work diff by diff. Once
every builder is done, invoke the `simplify` skill yourself on "the changes in
BASE..HEAD". Don't leave it to the builder: it may dispatch agents, and a builder
spawns none.

- **It changed something** → run the full suite. Green: commit the cleanup as one
  commit. Red: `git stash push -u -m "simplify: broke tests"`, name the stash in
  the final report, and review the build as the builder left it.
- **No such skill in this harness** → skip the step and say so in the final
  report.

BASE does not move: the review covers the cleanup too.

## Final review

First run `scripts/review-package PLAN_FILE BASE HEAD`. It writes the commit list
and full diff to a file. If it refuses the range (exit 3: no commits, or HEAD
does not descend from BASE), the work was committed somewhere else. Find it
before going on, because a review of an empty range passes.

Then get two things, and start fixing only when you have both:

- **`/code-review` at `high`.** Invoke the `code-review` skill with
  `high BASE..HEAD`. Always give the level and the range: without them it reuses
  an earlier level and may skip commits already pushed. It can run in the
  background, so wait for its findings. If the harness has no such skill,
  dispatch one fresh subagent to review the range for bugs, and say so in the
  final report.
- **Your own check against the plan.** `/code-review` isn't documented to compare
  a build with its spec, so do that yourself. Read the packaged diff against each
  "Done when", Review Focus line and Global Constraint; from a spec, against
  everything it decided. Look for what is missing, what nobody asked for, and
  exact values or names that differ. Treat the build report as claims: confirm
  that the verifications it names were run, not only asserted. Where the plan is
  silent on an input, judge by what a reasonable person using the software would
  expect. Gaps join the findings. Behavior you noticed and set aside goes in the
  final report with the reason.

**Plan-mandated findings** — anything that conflicts with what the plan requires
— are the user's call. Put the finding beside the plan text and ask which
governs; the `advisor` skill's tiers say who answers. Don't dismiss the finding,
and don't make a fix that contradicts the plan without an answer.

**One fix wave.** Fix small findings yourself (a few lines each, nothing to
design), commit them and re-run the tests that cover them. Give anything larger
to **one** fix subagent with the complete list, not one fixer per finding: each
would rebuild context and re-run suites. It appends its report, naming the
covering tests and their output, to `<workspace>/build-report.md`. When the user
reviews each task, show them the fixes as a diff too.

A fix subagent's work gets one scoped re-review: run
`scripts/review-package PLAN_FILE FIX_BASE HEAD` (FIX_BASE = the head that was
reviewed) and dispatch [re-review-prompt.md](re-review-prompt.md). Fixes you made
yourself take none; name each in the final report. There is no second wave.

**Adjudication.** Once the fixes and any re-review are in, rule once on each
finding still open, and record every ruling in the final report:

- **Reviewer wrong, or contestable** — the code stands; record why.
- **Real, but nothing depends on it** — deferred; it also goes in the PR
  description if one is opened.
- **Real and load-bearing** — it undermines what was built or reveals a plan
  defect. Stop, and report the finding, the plan text it collides with, and what
  the fix wave tried.

## Finish

Read `## Advisor rulings` from the build report before the next step deletes it;
the builder's reply carried only their count. Then delete this plan's workspace
(`rm -rf <workspace>`) and no other.

Report what was built, the verification status, the advisor's rulings with
`unclear` first, anything deferred with its ruling, and the branch. Integration is
the user's decision: present the options and wait.
