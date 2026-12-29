---
name: qa-run
description: Use when somebody wants a branch tested hands-on with evidence, or a QA report a third party will read — a bug bash, a pre-release pass, "test this properly and show me". Costs a full run, so don't fire it for a routine check.
user_invocable: true
---

# QA run

Plan the scenarios, hand execution to a subagent that drives the real app,
spot-check what comes back, and publish an illustrated report.

**The report is the deliverable**: a self-contained HTML file that someone who
didn't run the tests can read and act on. Summarize what was found and stop
there. Don't write to a tracker, commit fixes or write automated tests.

If nobody outside the session will read the result, this is the wrong skill.
Check your own change yourself, or use `screenshot` to show a page.

Resolve the environment card (below) before step 1, because step 2 acts on it.

### 1 · Read the claims

Take the claims from the **PR description** first, then a **plan or spec**, and
only then **the diff**. A diff says what changed, not what was promised, and the
promise is what you are testing.

Turn every claim into a numbered scenario with an expected outcome. Then add this
floor, which is not optional:

- the happy path end to end, through the UI, as the accounts a real user would be;
- every lifecycle verb the feature has: re-submit, cancel, delete, re-create;
- guards, as a table of exact expected status codes, hit directly rather than
  through the UI;
- at least one invariant asserted against the data store, not read off a screen;
- the repo's own test floor for the touched area;
- shared code the diff touched, exercised through its other consumers.

Give scenarios ids that group by phase: `A1…A6` issuing, `B1…B4` redeeming.

### 2 · Stand it up

**The tester never sets up the environment.** That is the most failure-prone part
of a run and needs the most judgment. Do it yourself, or hand it to one capable
subagent when it will be long and noisy, and ask back for the URLs, each repo's
sha, the server start times and any environment-card line that was wrong.

Dispatch nothing until all of these hold:

- **The branch is checked out where you think it is**, in every repo under test,
  and you have each sha for the report.
- **The servers are serving this checkout.** Compare each server's start time
  with the checkout. A backend may hot-reload where a bundler won't, and a server
  older than the checkout is running the old code.
- **The safe environment is confirmed** before anything writes. Test accounts may
  be created only in a local environment. Anywhere else, use the seeded ones and
  never create one.
- **Login is done and the browser profile is released.** One process at a time
  can hold a persistent profile, so let the login helper exit before you dispatch.
- **The feature is reachable.** Walk to the entry screen yourself and confirm the
  first scenario's starting state exists.
- **The run directory exists**, with an empty `screens/`.

If any of these can't be made true, stop and say so.

### 3 · Ground truth

Against the system now running, resolve with queries and direct API calls what is
actually true in it: whether the feature's flags are on, whether the rows it
needs exist, which defaults or fallbacks will fire, and which account and tenant
the run will use. Do this yourself, not through the tester.

- An expectation like *"a plausible score appears"* cannot fail. Pin the value.
- **A tester that computes its own expectation and then checks it has tested
  nothing.** The expectation is fixed before the run, by someone who is not also
  looking at the screen.

Record where each fact came from; it goes in the report as
`groundTruth[].source`. A fact with no source is a guess.

### 4 · The gate

Show the numbered scenarios with their expected values, ask with
`AskUserQuestion` whether to run them as planned or cut scope, and **wait** for
the answer. A person has to be present, so this skill doesn't run in CI or on a
schedule.

### 5 · Dispatch

Send **one tester by default**, prompted from [tester-brief.md](tester-brief.md)
with every `<…>` filled in, since the subagent can't see this conversation. Spell
out the spec's deliberate non-features, or they come back as defects. Don't drive
the app yourself: a full run burns most of a context window.

**Use a mid-tier model by default.** Steps 2–4 already made the judgments, so
what is left is to navigate, capture and report exact strings. Use the most
capable model when:

- the app is unfamiliar or the run is exploratory;
- scenarios turn on telling a setup problem from a defect, which is judged live;
- a cheaper tester already came back with prose, vague observations, or
  screenshots that didn't match its claims.

**Chain testers one after another** when the plan exceeds roughly fifteen
scenarios, or spans phases that hand off through application state (author
something, respond to it, read the results). Give each a short written handoff:
what now exists, its identifiers and URLs, and what remains.

**Never run two browser testers in parallel**: they would compete for the one
browser profile. API probes, data-store checks and test suites can run alongside
a browser tester.

**When a tester bounces, fix the environment and send it back.** The brief tells
it to stop on a broken environment rather than repair it, because a scenario that
passes after a repair has tested the repair. Re-dispatch with only the scenarios
that lack evidence, what now exists, and what was actually wrong, so that it
isn't reported as a defect. Then correct the environment card.

### 6 · Spot-check

Before writing anything, open **two or three of the returned screenshots**,
riskiest scenarios first, and confirm they show what the findings claim. Send
back a scenario whose `observed` quotes nothing, and any return that is a
narrative instead of per-scenario data.

### 7 · Report

Classify every finding:

- **defect** — the code is wrong;
- **known gap** — deliberately not built, and named as such in the spec;
- **setup problem** — the environment lacked something the feature needs. A
  missing affordance can be a flag that is off or an unseeded row, so check the
  ground truth before calling it a defect.

A headless browser has no share sheet and may refuse clipboard writes. A fallback
firing there is designed behaviour: list the tiers it couldn't reach under not
covered.

Read [report/contract.md](report/contract.md), the field-by-field contract, then
write `findings.json` and build the page:

```bash
node <this skill's dir>/report/build-report.mjs <run-dir>   # -> <run-dir>/report.html
```

It needs only Node. The script refuses to build on a missing image or a dangling
id; fix the JSON rather than working around it.

## The environment card

Resolve these facts **cheapest first**: the repo's own agent instructions, then
any app-launching skill available in the session, then the user. Write them to
`docs/qa/environment.md`, **with where each line came from**, so that the next
run is free and a stale fact can be traced.

```markdown
# QA environment — <app>
Start          `<command>` (:<port>) · `<command>` (:<port>)        <- asked
Safe-env check <how to confirm this is the local/disposable env>    <- resolved
Clean state    <procedure, or "none — data is additive">            <- asked
Accounts       <seeded credentials>. New ones: local only.          <- project skill
Branch         <where the branch under test is checked out>         <- repo instructions
Test floor     `<test command(s)>`                                  <- repo instructions
Evidence       `<how to query the data store directly>`             <- resolved
Report home    `<where dated report directories go>`                <- repo instructions
```

Correct a fact that turns out wrong in the card before the run ends.
