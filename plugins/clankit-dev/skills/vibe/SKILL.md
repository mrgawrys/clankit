---
name: vibe
description: "Use when the user wants something built right now with no process — quick and dirty, in this session or handed to a single subagent. Trigger on \"/vibe\", \"vibe it\", \"just build it\", \"quick and dirty\", or when the routing menu's vibe answer is picked. Builds straight from a spec, a plan, or a bare ask."
user_invocable: true
---

# Vibe

Build it now and stop when it works.

## Here or in a subagent

If the turn carries a `Context: X tokens used` line past ~150K, hand the build to
one subagent and say so in one line. Otherwise build here. Don't ask; a user who
already said where has answered.

## The rules of the mode

- Work straight from the spec, the plan or the ask.
- Handed an overview (`*-overview.md`), build one part, never all of it. If the
  user named it ("vibe part 3"), build from that part's row and the decisions that
  hold across parts. If not, ask which.
- No plan workspace, no task list for approval, no dispatched reviews.
- Commit at each working step; the commits are the only trail this mode leaves.
- Verify the cheapest honest way: run the thing, or the tests the change touches.
  Write new tests only where the repo's conventions clearly expect them.
- Repo rules still bind. A migration gate or a formatter rule is not process to
  skip.
- Stop only when genuinely blocked, or done.

## If it is handed off

Dispatch one subagent, once, on the session's model unless the user named
another. Its brief carries the spec or plan path (or the ask written out in full),
the repo path, and "The rules of the mode" verbatim. It works in the current
workspace, not a worktree. Relay its report without re-reading the diff.

The build is still un-reviewed; never present it as a lighter *review at the end*.

## Finish

Report what was built, how you verified it, and what to look at: a command to run,
a page to open, a diff to skim.

If the work is for someone else to pick up later, or deserves a reviewer that
didn't write it, say that a heavier mode fits better instead of vibing it.
