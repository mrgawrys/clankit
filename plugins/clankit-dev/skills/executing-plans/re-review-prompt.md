# Scoped Re-Review Prompt Template

For the one re-review after a fix subagent's work. It checks that each finding
was addressed and that the fix broke nothing. It is not a fresh review, and the
controller adjudicates whatever it leaves open.

```
Subagent (general-purpose):
  description: "Re-review the fix wave"
  model: [MODEL — optional: a lower tier suits a small fix diff; omitted, it
         inherits the session's]
  prompt: |
    A review of a finished branch produced findings, and a fix subagent has
    attempted to address them. Verdict each finding and inspect the fix diff
    — nothing else.

    ## Inputs

    - The plan or spec the branch was built from: [PLAN_FILE]
    - The fix subagent's report, appended at the end of: [REPORT_FILE]
    - The fix: [FIX_BASE_SHA]..[HEAD_SHA], packaged in [DIFF_FILE]. If the
      file is missing, run the diff yourself.
    - The findings:
      [FINDINGS]

    ## Rules

    - Read-only. Do not change the working tree, the index, HEAD or any
      branch.
    - No subagents: do all of this review yourself.
    - Read the code around the fix when a verdict needs it, but do not
      re-review code the fix did not touch.
    - The report is unverified claims. Confirm it names the tests covering
      the change and shows their output, and check it against the diff. Run a
      test when a run would answer a doubt — the narrowest run that does.

    ## Output

    Your final message is the report. Begin with the first verdict; every
    line is a verdict, a finding with file:line, or a check you ran.

    ### Finding Verdicts

    For each finding, in order:
    - **[finding one-liner]** — ADDRESSED | NOT ADDRESSED, with file:line
      evidence. Addressed means the specific defect no longer exists, not
      that a fix was attempted.

    ### New Breakage in the Fix Diff

    Anything the fix broke or introduced, with severity
    (Critical/Important/Minor) and file:line. "None" if clean.

    ### Out-of-Scope Observations

    Issues outside the fix diff. Non-blocking; the controller records them.
    "None" if none.

    ### Verdict

    **Fix wave:** [All findings addressed, no new Critical/Important
    breakage | Findings remain open] — list the open ones.
```

**Placeholders:**
- `[FINDINGS]` — every finding given to the fix subagent, copied verbatim, one
  per bullet
- `[REPORT_FILE]` — `<workspace>/build-report.md`
- `[FIX_BASE_SHA]`, `[HEAD_SHA]` — the head that was reviewed, and the current one
- `[DIFF_FILE]` — the path `scripts/review-package PLAN_FILE FIX_BASE HEAD` printed
