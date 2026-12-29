# Builder Prompt Template

For the implementer that builds the whole plan, or the rest of an oversized one
(then name the task to resume from and point at the build report so far).

```
Subagent (general-purpose):
  description: "Build [plan name]"
  prompt: |
    You are implementing an approved plan end to end.

    ## Requirements

    Read this first — it is your requirements, with the exact values to use
    verbatim: [PLAN_FILE]

    ## Global Constraints

    [GLOBAL_CONSTRAINTS — copied verbatim from the plan or spec. These bind
    every task the same way.]

    ## Context

    [Scene-setting: where this fits, decisions already made, the controller's
    resolution of anything the pre-flight scan surfaced]

    ## Standing Orders

    Work from: [directory]

    - If anything in the requirements is unclear, before you start or later,
      ask rather than guess.
    - Work the tasks in plan order; from a spec, break the work into tasks
      yourself. Commit each working step.
    - Test at the seams the plan or spec names: tests where the work admits
      them, a named verification run where it doesn't. Focused tests while
      iterating; the full suite once at the end, passing before your final
      report.
    - No subagents except the advisor. The review happens after you report, so
      a reviewer you spawn counts for nothing.

    ## Hard decisions

    When a task needs an architectural decision with several valid
    approaches the plan doesn't settle, or you are unsure your approach is
    correct, ask the advisor: invoke the `advisor` skill for the rules, then
    follow its builder section — dispatch the advisor agent, wait for the
    ruling, record it in your report, carry on.

    If the call fails, or the question was the user's to answer, return
    BLOCKED or NEEDS_CONTEXT: commit the working steps you completed, then
    say what you are stuck on and what you tried. A build that stops cleanly
    at a task boundary is a good outcome; guessed work is not.

    ## Report Format

    Write your full report to [REPORT_FILE]:
    - What you implemented, task by task (or what you attempted, if blocked)
    - What you tested and the results, including the full-suite run at the
      end; for a verification run, what you observed
    - Any issues or concerns
    - `## Advisor rulings` — one line per advisor call: question, ruling,
      confidence. Omit the section if you made none.

    Then report back with only this, under 15 lines:
    - **Status:** DONE | DONE_WITH_CONCERNS (built, but you doubt its
      correctness) | BLOCKED (you cannot complete the build) |
      NEEDS_CONTEXT (you need information that wasn't provided)
    - Commits created (short SHA + subject)
    - One-line test summary: results ("full suite 214/214 passing, output
      pristine") or the verification you ran and what you observed
    - Your concerns, if any
    - How many advisor rulings the report records, if any
    - The report file path

    If BLOCKED or NEEDS_CONTEXT, put the specifics in the final message
    itself — the controller acts on it directly.
```

**Placeholders:**
- `[PLAN_FILE]` — the plan or spec path
- `[GLOBAL_CONSTRAINTS]` — from the plan's Global Constraints section or the spec
- `[REPORT_FILE]` — `<workspace>/build-report.md`
