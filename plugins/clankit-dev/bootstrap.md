# Clankit Flow

Route before you build.

## Triage — do this first, in one turn

| The ask | What to do |
|---|---|
| A question, or thinking out loud | Answer it. |
| A change that's small and unambiguous | Make it and verify it. |
| Anything else | `clankit-dev:brainstorming` — design it first. |

Infer how to verify, never ask: tests in the repo's idiom for code in a repo
that has them, a named verification run for what tests can't show (UI, external
systems), a read-back for prose and config.

## Routing — when a spec is written, or opened

When `brainstorming` has written a spec, or the user opens one to work on it,
ask how to build it. Use one `AskUserQuestion` with these four answers, and
recommend one with your reason. After a brainstorm the question also names the
spec's path, because picking a mode approves the spec.

| Mode | What the user gets | Runs as |
|---|---|---|
| **Vibe** (minutes, no safety net) | Built right now, no review; they eyeball the result | `vibe`, here or in one subagent once context passes ~150K |
| **Review each task** (their time) | Built in this session; they approve each task's diff, and one machine review runs at the end | `executing-plans`, inline |
| **Review at the end** (hands-off) | One subagent builds it all and an independent review checks the finished branch | `executing-plans`, delegated |
| **Plan first** (adds a plan file) | A plan file to read, then a second question about how it gets built | `writing-plans` |

- The spec comes before the menu unless the user says to skip it. If there is
  nothing to build, the spec is the deliverable and there is no menu.
- Typing a skill answers only that skill's question: `/writing-plans` asks for a
  plan file and says nothing about gates.
- A plan with a `## Handoff` section already records the mode. Resume where it
  says.
- An overview (`docs/specs/*-overview.md`) is not a spec and gets no mode menu.
  When the user opens one or starts a part of one, follow "Starting a part" in
  `brainstorming`. If they named both the part and a skill ("vibe part 3"), run
  that skill on that part.

## Gates are questions

A gate is a question the user answers, not a decision announced with a window to
object ("flag if you disagree", "shall I proceed?"). One answer does not close
another question: where the work happens says nothing about the mode or the
gates. A build with no mode behind it asks for one before task 1.

**What the user must read goes in the turn's final message.** Prose written
before a tool call can reach the user only as a one-line summary, and an
`AskUserQuestion` dialog hides whatever sits above it. Put everything needed to
answer inside the dialog. When that doesn't fit, end the turn with the
explanation and a plain-text question instead: numbered options and your
recommendation, no dialog.

**A user who says they won't be answering is away** until their next message.
Gates then go to the `advisor` skill's away tier. Never infer it from silence.
A session launched to run unattended (scheduled, headless) has said so from the
start: it gets no menu, and work that needs a mode runs as *Review at the end*.

## Skills

Invoke a skill when one covers the task, and follow it. CLAUDE.md and direct
requests outrank skills; skills outrank your defaults.
