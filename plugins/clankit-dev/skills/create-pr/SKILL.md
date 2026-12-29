---
name: create-pr
description: Use when creating or opening a pull request, or when a PR needs visuals — screenshots of a new feature, a before/after comparison, an annotated callout, a diagram or generated panel. Composes the body, uploads images to GitHub's attachment CDN with nothing committed to the branch, and opens a draft PR. Triggers on "create a PR", "open a PR", "add a screenshot to the PR", "show before and after".
user_invocable: true
---

# Create a PR

Compose the body, add visuals if the diff earns them, and open a **draft** PR.
No image is ever committed to the branch or pushed to a side branch.

## Step 1 — Read the diff, pick the visuals

A visual is worth adding when the PR makes a claim a reviewer cannot check by
reading the diff. Most PRs need one kind at most.

| The change is | Show |
| --- | --- |
| A visual change to existing UI | **Before / after**. If a "before" is expensive to get, show the after states |
| A new screen, flow or feature | **1–4 screenshots** of the states that matter |
| An interaction, animation or multi-step flow | **An animated GIF**, under about 6 s and 10 MB |
| Architecture, data flow, state machine | **A mermaid diagram** in the body; GitHub renders it, so there is no upload |
| Real but invisible in the diff, such as a multi-file refactor | **A generated panel** (Step 4) |
| Measurable: timings, memory, bundle size, query counts | **A table** in the body, plus a panel if there is a threshold to draw. This applies to config and build PRs too |
| One element among many | **An annotated screenshot** (Step 5) |
| Clear from the diff | **Nothing**. Say so in one line |

## Step 2 — State the plan

Before gathering anything, state in about five lines what the body will contain,
which images it needs and where each comes from (captured by you or supplied by
the user), and how many uploads that makes.

- **Opening the PR:** follow the user's own rules on whether to ask first.
- **Uploading images:** always ask first. Everyone who can see the repository can
  see an upload, on a public repository that is everyone, and there is no way to
  delete it. One approval of the plan covers all the images in it.

## Step 3 — Capture

Capture with the `screenshot` skill, from a clean session: a page you typed test
data into carries that data into the PR.

**Don't touch the working tree to get a "before".** Never stash or check out the
base branch there. Use a separate worktree, a deployed environment running the
base branch, or a shot from the user. If you are about to change UI, take the
"before" first.

**Screenshots must not contain real people or private data.** Use seed or demo
data, or an obviously fake account. Check each image for real names, emails,
salaries and recognisable customer branding. Redact with
`magick in.png -fill black -draw "rectangle x1,y1 x2,y2" out.png`, or describe
the screen in words. If you can't tell whether something is real, ask before
uploading.

To make a GIF from frames: `magick -delay 60 -loop 0 f*.png demo.gif`.

## Step 4 — Generated panels

Use mermaid for nodes and edges. Use a panel for numbers, text hierarchy or a
before→after composite, which mermaid cannot lay out.

```bash
cp <skill-dir>/templates/infographic.html /tmp/panel.html
# edit the HTML
<skill-dir>/scripts/render-html.sh /tmp/panel.html /tmp/panel.png 1200 200
```

Run the renderer inside a repo whose `node_modules` has `playwright`. The height
is a minimum; the content decides the rest.

Show one idea, with real numbers and file paths from the diff. Say in the
subtitle how the numbers were measured, and draw any threshold as a labelled
dashed line. Keep the template's light background and border, because an image
cannot follow GitHub's theme.

## Step 5 — Annotate, inspect, upload

```bash
magick shot.png -stroke '#dc2626' -strokewidth 4 -fill none \
  -draw "roundrectangle 120,180 520,260 8,8" shot-annotated.png
```

Read every image back before uploading it, and check for clipped text, wrong
numbers and private data. Then upload any number of files in one call:

```bash
<skill-dir>/scripts/gh-upload.sh /tmp/shots/before.png /tmp/shots/after.png
# before.png<TAB>https://github.com/user-attachments/assets/...
```

The script detects the repository and checks each URL before printing it. It
calls an **undocumented** GitHub endpoint, the one behind drag-and-drop in the
web UI. If it exits non-zero, stop: give the user the PNG paths to drag in
themselves and say why. Don't improvise another way to host the images, and
never put an unverified URL in a PR body.

## Step 6 — Compose the body

The body helps a person decide how to review. Reviewers run AI on the diff
anyway, so leave out what they can regenerate from the code. One screen at most.

- **Open with a TLDR**: 1–2 sentences or up to 4 bullets, enough to understand
  the PR without reading on.
- **What and why, in a few sentences.** Provenance counts ("mirrors the existing
  export endpoint, most code copied from there"), because it tells the reviewer
  what is actually new.
- **Optionally:** what to look at in particular; what this PR is *not* (deferred,
  out of scope, known gaps); related PRs, docs, tickets.
- **Nothing GitHub already shows.** Stacked on another PR: the base branch says
  so. The ticket: an id in the title or a tracker bot's comment — link it only
  when neither carries it, and never in the TLDR. Linking PRs that aren't the
  base (deploy order, the other repo's half) still earns its place.
- **Never:** module-by-module change lists, function or file inventories, API
  contract dumps, or a Verification section, since CI already says the tests
  pass. Mention verification only to report real manual or usability testing.
  Detail genuinely worth keeping goes in a collapsed `<details>` appendix at the
  bottom, a follow-up comment, or a linked doc.

**Put every image inline, full width, one per row, with a caption** saying what
to notice. Few reviewers click through, and on private repos the click-through
link expires within minutes, so side-by-side tables, pixel widths and
`<details>` make screenshots unreadable. Without `width="100%"` a narrow
screenshot stays at its natural size. The most important image goes above the
fold.

```markdown
<img src="$BEFORE" width="100%">

*Before: …*

<img src="$AFTER" width="100%">

*After: …*
```

## Step 7 — Attach

Write the body to a file, because the shell mangles long `--body` strings.

- **New PR:** `gh pr create --draft --body-file /tmp/pr-body.md`, with the base
  branch detected from the repo, not assumed.
- **Existing PR:** show the user the full body and wait for approval before
  `gh pr edit`. Once review has started, prefer a comment: it notifies reviewers,
  and a body edit does not.

Finish by giving the user the PR URL and what you captured, generated, uploaded
and skipped.

## Unattended runs

When an autonomous flow such as `autopilot` invokes this skill, nobody can answer
the upload question in Step 2. Skip the question, not the work: start Storybook
or the dev server and capture as usual. Skip a shot only if it needs the user,
and say why. Inspecting every image before upload still applies in full; if you
can't tell whether something in it is real, leave that image out.
