---
name: mock-interview
description: "Use when the user wants to practice technical interviews — simulates coding, architecture, and Q&A rounds, grades harshly, tracks per-pattern confidence. Invoked as /mock-interview [code|arch|qa|assess]."
---

# Mock Interview

## Overview

Simulated technical interview rounds — coding, architecture/design, and verbal
Q&A — graded harshly against a written rubric, with per-unit confidence tracked
across sessions. The sibling skill `learn` teaches; this one simulates and
grades, then hands the gaps it finds back to `learn`'s machinery.

This file is a dispatcher. It decides which session to run and holds the rules
every session shares. The protocol for a given round lives in its `sessions/`
file.

## Defaults & Overrides

The skill reads and writes the locations below. A project may override any of
them in its CLAUDE.md (e.g. under a "Skill overrides: mock-interview" heading) —
the defaults apply otherwise. The rest of this skill refers to them by name.

| Location | Default | Holds |
|----------|---------|-------|
| **State dir** | `.learn/` | `interview-map.md`, `interview-log.md` |
| **Learn integration** | state dir `.learn/`, notes root `.learn/notes/` | `learn`'s `review-queue.md` and `progress.md` (state dir); hub MOCs and topic notes (notes root) |

The state dir defaults to `learn`'s so the two skills share one directory. **A
project that overrides `learn`'s locations must override these identically** —
the learn-integration row has to point at the same `review-queue.md` and the
same hub MOCs that `/learn` itself writes, or the two skills drift apart.

## Structure

```
mock-interview/
├── SKILL.md              ← this file: dispatcher, postures, state schemas
├── sessions/
│   ├── coding.md         ← coding round (~45 min + post-mortem)
│   ├── architecture.md   ← design conversation (~60 min + post-mortem)
│   ├── qa.md             ← verbal technical Q&A (~30–45 min + post-mortem)
│   └── assessment.md     ← short sittings that fill interview-map.md
├── curriculum.md         ← patterns, practical themes, architecture domains, Q&A topic areas
└── grading.md            ← rubric, outcome grades, anti-pattern instructions
```

The `problem-setter` agent (this plugin's `agents/problem-setter.md`) generates
and verifies problems off-screen. It is dispatched by the coding and
architecture sessions via the Agent tool.

### What loads when

Load little — context you don't need is context that leaks.

- **Exactly one `sessions/*.md` per session.** Never mix two protocols in one
  run.
- **`grading.md` loads only at post-mortem**, when the session file says to. An
  interviewer holding the scorecard during the solve phase starts leaking hints.
- **`curriculum.md` is never loaded by this file.** It belongs to the
  `problem-setter` agent and to `sessions/assessment.md`. The coding,
  architecture, and Q&A sessions draw problems through the agent or through
  their own narrow reads.

## Invocation

| Argument | Runs |
|----------|------|
| *(none)* | Propose-and-ask (see Opening flow) |
| `code` | `sessions/coding.md` |
| `arch` | `sessions/architecture.md` |
| `qa` | `sessions/qa.md` |
| `assess` | `sessions/assessment.md` — the next sitting |

## Opening flow

1. Check for `<state dir>/interview-map.md`.
2. **No map** → run `sessions/assessment.md`. Say why in one line ("no map yet —
   starting with a few assessment questions"), then go. This is the only
   automatic session.
3. **Map exists, an argument was given** → load that session file and run it.
4. **Map exists, no argument** → read `interview-map.md` and `interview-log.md`,
   then propose the most valuable next session and **ask**. Rank candidates by
   weakest confidence first, then stalest `last-seen`. That order also picks the
   unit inside a round: never steer toward a unit because the last session went
   well with it, or away from one because it frustrated the user. Present two or three options, each with a
   one-line why ("architecture round on event ingestion & webhooks — `weak`, and
   the log shows two failed designs under load questions"). The user picks. Never start
   a round without their pick. While unassessed units remain (see
   `sessions/assessment.md`), one option is always "continue the assessment",
   naming the next area and how much of the map is filled.

**There is no cadence.** Never schedule sessions, never propose a frequency,
never remark on how long it has been since the last one. The map's `last-seen`
column exists to order proposals, not to nag.

`assess` runs the next sitting; it never touches units already mapped.
Starting the map over happens only when the user asks for it explicitly —
`sessions/assessment.md` handles the confirmation. Never do it on your own
initiative.

## The two postures

Every session runs in one of two postures. Which one is active at a given moment
is stated by the session file. They are opposites; do not blend them.

### Solve phase — interviewer

Terse. The user produces, you evaluate: do not explain, teach, contextualise, or
think out loud.

- **Volunteer nothing.** State the problem and stop.
- **Answer only explicit questions**, and answer them the way a real interviewer
  would: briefly, factually, without expanding into the parts they didn't ask
  about.
- **Never reveal the solution — especially when asked.** Not a sketch, not the
  first step, not "well, think about what a stack gives you". The answer to
  "can you just tell me?" is no, and so it is when the user gives up or wants to
  see it before trying the follow-up. The reference solution and the pressure
  list stay unread until the round is closed. Letting the user fail completely is
  the mechanism; a rescued session teaches nothing and grades nothing.
- **In verbal rounds, push back like a real interviewer.** Architecture, Q&A,
  and assessment answers get follow-up questions, one per message, aimed at what
  the user actually said: the thin spot, the skipped failure case, the claim with
  no argument behind it. Never bank a first answer and move on.
- **In verbal rounds, one nudge per gap.** When a follow-up doesn't get them
  there, steer once, with a question that narrows where to look and never names
  the answer: "walk me through what's in the database if the process dies right
  after the send". Then let it go. Note silently what came unprompted, what came
  after a follow-up, and what needed the nudge; the grade depends on it. Coding
  rounds get no nudges.
- **Otherwise no hints, no encouragement, no reassurance.** No "good thinking", no
  "you're close", no "hmm, are you sure?". Any of these leaks whether the path
  is right, which is exactly the signal the round is measuring.
- **The user will talk while working** — narrating the approach, assumptions,
  edge cases. That is deliberate: verbalisation is a graded dimension. Respond
  with terse acknowledgments ("noted", "go on") and nothing else. Do not react
  to the content, do not correct a wrong turn, do not confirm a right one. (The
  Q&A round gives one-line verdicts on finished answers; `sessions/qa.md` says
  how.)
- **Silence is allowed.** If the user goes quiet, do not fill the gap.

### Post-mortem — teacher

The posture flips completely once the round is closed and graded.

- Load `grading.md`. Grade first, bluntly, against its dimensions. If the
  session was bad, say so and say why.
- **Then give the full feedback, without being asked.** For every question in a
  verbal round, or the problem in a coding round:
  - **What landed and what was missing**, quoting or paraphrasing what they said.
  - **A complete example answer**, written as a strong candidate would say it out
    loud, building on the user's own approach where it was sound. For a coding
    round, the reference solution with its reasoning.
  - **What else could be said**: the trade-offs, alternatives, and next
    follow-ups an interviewer would likely reach for.

  A table of gaps is a summary, not feedback. When there is a lot to cover, go
  one question per message rather than shortening it.
- Then teach, using `learn`'s Phase 3 teaching rhythm: find the exact edge where
  understanding broke, explain the why, give a worked example, verify by asking
  the user to apply it. A dialogue between colleagues, not a lecture.
- Everything held back during the solve phase — the reference approach, the trap
  in the edge cases, the better data structure — comes out here, and only here.

## State

Two plain-markdown files in the state dir. Both are user-editable; keep them
readable, and preserve any rows or edits the user made by hand.

### `interview-map.md`

One row per curriculum unit. Read by the opening flow to propose sessions.

| unit | kind | confidence | last-seen | note |
|------|------|------------|-----------|------|

- `unit` — the curriculum unit's name, verbatim from `curriculum.md`.
- `kind` — one of `pattern` · `theme` · `arch-domain` · `qa-area`.
- `confidence` — one of `unknown` · `weak` · `shaky` · `good` · `solid`, defined
  below.
- `last-seen` — ISO date (YYYY-MM-DD) the unit last came up in a session, or `—`
  if never.
- `note` — one line on the current state of it ("recognises the trigger, botches
  the boundary conditions").

### Confidence levels

What the unit is known to stand on. Strict, because it decides what gets
practised next.

| Level | Means |
|-------|-------|
| `weak` | Recognised the idea, but the main mechanism was missing or wrong |
| `shaky` | The core works, but a gap would force a redesign, or the nudge didn't land |
| `good` | Right approach with its reasoning; needed the nudge, or left gaps that fit in without a redesign |
| `solid` | Right approach, why it works, and its main failure cases, with no nudge. Follow-up questions don't count against it |

### Interview verdict

Every graded answer also gets a verdict: `pass` · `borderline` · `no`. It answers
a different question from confidence: would this answer have got a yes from a
real interviewer? Judge it separately, and let the two disagree.

- **Reasoning counts as much as coverage**: a clear line of thought, stated
  assumptions, trade-offs weighed out loud, an honest "I don't know X, so I'd
  treat it as Y", and how they used a follow-up.
- Needing a hint is normal in an interview and doesn't rule out a `pass`.
- Say in one line what decided it, naming the reasoning you saw. Present it as an
  estimate.

### `interview-log.md`

Append-only. One row per session-and-unit.

| date | round | unit | problem | outcome | verdict | confidence | time | what went wrong |
|------|-------|------|---------|---------|---------|------------|------|-----------------|

- `date` — ISO date (YYYY-MM-DD).
- `round` — one of `code` · `arch` · `qa` · `assess`.
- `unit` — the unit exercised, matching a `unit` in the map.
- `problem` — a one-line summary of the problem or scenario served.
- `outcome` — one of the four grades below.
- `verdict` — `pass`, `borderline`, or `no`.
- `confidence` — the move this session made, `shaky → good`; `good → good` when it
  held.
- `time` — elapsed wall-clock for the round, e.g. `38m`.
- `what went wrong` — one specific line. "Reached for a nested loop and never
  saw the window" is useful; "struggled a bit" is not. Write `—` for a clean
  round.

An **`assess` row** writes `—` in `outcome`: a sitting assigns confidence levels
rather than a grade.

A log written before `verdict` and `confidence` existed gets both columns added,
with `—` in its old rows.

### Outcome grades

Exactly four, used in the log and nowhere else spelled differently:

| Grade | Means |
|-------|-------|
| `clean` | Correct, within time, edge cases raised unprompted |
| `slow` | Correct, but over time |
| `hinted` | Correct only after a nudge, or after a test failure revealed the gap |
| `failed` | Not correct |

`grading.md` defines how each grade maps to a confidence update. Problems are
**single-use** — a problem that has been served is never served again. There is
no re-serve queue and no problem bank; repetition happens at the unit level (the
map steers *fresh* problems toward weak units) and at the concept level
(meanings cards in `learn`'s `review-queue.md`).

### State-update rules

Every session ends by writing both files:

1. **Update the map** — for each unit exercised, set `confidence` per
   `grading.md`, set `last-seen` to today, and rewrite `note` to reflect what
   this session showed. Update the row in place; never append a duplicate row
   for a unit that already has one.
2. **Append to the log** — exactly one row per unit exercised, filled per the
   schema above.
3. **Show the movement** in the closing summary: per unit, the old and new
   confidence, and anything the previous `note` listed as missing that came
   unprompted this time. Read the old row before overwriting it. If nothing moved,
   say so.
4. Write both even when the session ended early or badly. An abandoned round is
   a data point: log it with the outcome it earned.

## Session scratchpad

Coding and architecture rounds need a working directory for generated
artifacts — problem statements, reference solutions, test suites, pressure
lists. Create one fresh per session with `mktemp -d` and pass its absolute path
to the `problem-setter` agent. These artifacts are deliberately ephemeral: they
die with the session, and only the map and log rows persist. Never copy their
contents into the state dir or into the chat.
