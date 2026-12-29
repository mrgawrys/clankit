---
name: learn
description: "Use when the user wants to study, practice, or assess their knowledge on any topic. Invoked as /learn or /learn <category>. Probes what they know, teaches the gaps, and saves lasting markdown reference notes."
---

# Adaptive Learning Companion

Interactive learning sessions that assess knowledge through conversation, teach where there are gaps, and create lasting reference notes. Works with any learning track — not limited to programming.

Every session runs in this order: pick the track (Phase 1, steps 1–3), review what is due (Phase 0), pick a category (Phase 1, step 4), then assess, teach and save (Phases 2–4).

## Defaults & Overrides

The skill reads and writes the locations below. A project may override any of
them in its CLAUDE.md (e.g. under a "Skill overrides: learn" heading) — the
defaults apply otherwise. The rest of this skill refers to them by name.

| Location | Default | Holds |
|----------|---------|-------|
| **Notes root** | `.learn/notes/` | Hub MOCs (at its root), track folders, `Glossary.md` |
| **State dir** | `.learn/` | `review-queue.md` (recall items, see Phase 0a), `progress.md` (session log) |
| **Templates** | `templates/` in this skill's directory | `hub-moc.md`, `category-moc.md`, `topic-note.md` |

Note conventions default to the bundled templates' style — wikilinks and
foldable callouts (Obsidian-flavored markdown; they degrade to plain
blockquotes elsewhere). Projects may also override link style, tag
conventions, and language.

## Structure

```
<notes root>/
├── <Track Name>.md                    ← Hub MOC (entry point for a learning track)
└── <Track Name>/
    └── <Category>/
        ├── <Category>.md              ← Category MOC
        └── <Topic>.md                 ← Topic notes
```

- **Hub MOC** — lists all categories with progress tables (Type: hub-moc)
- **Category MOC** — overview + topic table for one category (Type: category-moc)
- **Topic Note** — concept explanation + examples + end-of-chapter Q&A (Type: topic-note)

The matching template defines the format of each note type.

## Phase 0: Opening Review & Menu

### Phase 0a: Meanings review (mandatory, first)

Spaced repetition of concepts: "explain the idea" questions captured while teaching (Phase 3) and quizzed at the start of the next session. Run it once the track is selected (Phase 1, steps 1–3), before category selection.

**File:** `<state dir>/review-queue.md` — one markdown table, one row per recall question.

| Column | Meaning |
|--------|---------|
| `id` | Stable integer; on capture assign `max existing id + 1` (1 if the table is empty). |
| `track` | Hub MOC track name. |
| `topic` | Topic note the item came from. |
| `question` | The recall prompt. |
| `answer` | Terse memory-jog, not a full explanation — depth lives in the topic note. |
| `created` | ISO date (YYYY-MM-DD) captured. |
| `reviewed` | ISO date last graded (= `created` if never reviewed). Drives elapsed-time scheduling. |
| `due` | ISO date next due. |
| `interval` | Current interval in days. |
| `streak` | Consecutive "got it" count. |

**Select the batch** with the helper script in this skill's base directory:

```
node <skill dir>/select-due.mjs <state dir>/review-queue.md 5 <today>
```

It takes every row where `due <= today`, shuffles them so same-topic items don't cluster and
leak each other's answers, and prints `DUE_TOTAL`, `SELECTED` and `REMAINING_AFTER`, then up to
5 rows verbatim. A queue file that doesn't exist yet counts as nothing due.

If `SELECTED` is 0 at the start of a session, skip the rest of Phase 0, menu included, without
comment and go to Phase 1 step 4.

**Quiz the whole batch in one round-trip:**

1. Post all selected questions in a single message, numbered 1–N, each tagged with its topic.
   Ask the user to answer all of them in one reply, by number.
2. A number left unanswered counts as missed, unless the user says they're still working
   through the list.
3. Reply with one grading message covering every item in order: reveal the saved answer and
   state **got it** or **missed it** with a one-line reason (e.g. "you had the idea but missed
   the word 'transitive' — that's a miss"). Don't ask the user to confirm the grades.
4. The user can override any grade at any time ("override 3"), and their word is final.

**Scheduling:** interval ladder `1 → 3 → 7 → 16 → 35 → 90 → 180 → 365` days (stays at 365 thereafter).

```
elapsed = today − reviewed          (fall back to due − interval if `reviewed` is missing)
```

- **Got it** → `interval` = the first ladder rung **strictly greater than** `elapsed`; `streak += 1`.
- **Missed it** → `interval` = two rungs below the current one (floor `1`); `streak = 0`.
- Either grade → `reviewed = today`, `due = today + interval`.

Schedule from `elapsed`, not from the stored interval: a correct answer after a long gap proves
retention over that whole gap, so an absence doesn't keep refilling the due pile with material
the user knows. For the same reason a miss steps down two rungs instead of resetting to 1.

After grading every item, write `reviewed`, `due`, `interval` and `streak` back to the table.

**Then recommend notes to re-read.** Tally this session's results by topic note and list the
notes worth re-reading, highest miss rate (misses ÷ items quizzed for that topic) first:

- Give each note's `[[wikilink]]` and full path, and name the specific sections to re-read, based on the questions actually missed. Say what to skip if part of the note is already solid.
- Call out topics with 0 misses as "skip — solid right now".
- Flag pure-trivia misses (dates, names) as low priority, not study targets.
- If nothing was missed, say no re-read is needed and skip the ranking.

### Phase 0b: Menu

After a review batch, ask the user "What now?" and offer:

1. **Continue meanings review** — only if `REMAINING_AFTER` was above 0. Runs the next batch of
   5 (Phase 0a), then returns to this menu.
2. **Continue with learning** — always. Goes to Phase 1 step 4. The user saying they're done
   with the review means the same.

## Phase 1: Load Context

1. **Discover tracks** — Glob for `<notes root>/*.md` files with `Type: hub-moc` in frontmatter. These are the available learning tracks.
2. **Select track:**
   - If only one hub MOC exists → use it
   - If multiple → ask user which track (or match from args, e.g. `/learn full-stack databases`)
   - If none → ask user if they want to create a new learning track
3. **Read the Hub MOC** — parse all category tables and note each topic's status (see Skill Level Criteria).

> **Now run Phase 0**, then return here for step 4.

4. **Select category:**
   - If category specified in args (e.g. `/learn databases`) → match to category name (case-insensitive, partial match OK)
   - If no category specified → present categories with unassessed or weak topics as a compact summary, and ask user to pick:

```
Backend & Infrastructure: 6 topics (0 assessed)
Frontend: 5 topics (0 assessed)
...
```

## Phase 2: Category Assessment

**First visit to a category** (no category MOC exists yet): ask 3-5 broad probing questions that span the category, to find which topics the user is strong in and which have gaps. Make them practical and applied, never trivia: "How would you design...", "What happens when...", "Walk me through...", not "What is the definition of..." or "Name three types of...".

**Return visit** (category MOC exists): read the category MOC and pick the next unassessed or weakest topic.

## Phase 3: Topic Deep-Dive

Take one topic at a time; depth over breadth. Ask 2-3 probing questions on it, in the same applied style, and stop probing as soon as the answer is clear. If the user's answer is wrong, say so clearly but respectfully; don't hedge.

**If mastery demonstrated:**
- Tell the user they're solid on this
- Mark as `⏭️ skipped` in the Hub MOC table
- Ask if they want to continue to the next topic or stop

**If gaps found — enter Teaching Mode.** This is a dialogue between colleagues, not a lecture:

1. **Identify the edge** — ask follow-up questions to find exactly where understanding breaks down
2. **Explain the concept** — use analogies, real-world examples, diagrams-in-text. Explain why, not just what
3. **Give practical examples** — code snippets, architecture diagrams, real scenarios
4. **Verify understanding** — ask a question that requires applying what was just taught
5. **Go deeper if needed** — repeat until the topic is well covered

**Capture for review (automatic).** While teaching, silently note anything worth re-testing later. Don't interrupt the dialogue or ask the user to confirm; hold the items and write them out in Phase 4. There are two buckets:

- **Forgotten term / naming** (the user knew the idea but couldn't summon the *word*) → a **glossary** item: the `term`, a crisp ≤18-word `definition`, and the `source` topic note. Goes to `Glossary.md` only — it is a lookup reference, nothing quizzes it.
- **Concept gap** (a struggled-with idea or something taught from scratch) → a **meanings** item: a short recall `question` and terse `answer`. Goes to `review-queue.md` (schema in Phase 0a).

## Phase 4: Wrap Up and Save

After each topic, check whether the user wants to continue or stop, and respect "let's stop here" at once. When the session ends, save it. Create folders, MOCs and topic notes only when there is content to put in them, at the paths shown under Structure.

1. **Category MOC** — create or update from the `category-moc` template:
   - List all topics discussed with their assessed skill levels
   - Add any resources or links that came up
2. **Topic notes** — for each topic where teaching happened, create from the `topic-note` template:
   - Write clear concept explanations based on what was discussed
   - Include code examples and practical scenarios
   - Add Key Takeaways as bullet points
   - Add 3-5 end-of-chapter questions with foldable answers using `> [!faq]- Answer` syntax
   - Set `Skill-Level` in frontmatter based on assessment
3. **Hub MOC** — update the status and Last Reviewed date for each topic covered
4. **Progress log** — append a row to `<state dir>/progress.md`:
   ```
   | 2026-03-11 | Databases | Normalization, Indexing | intermediate — good on 1NF-3NF, gaps in index optimization |
   ```
5. **Captured items** — write out each bucket that isn't empty:
   - **Meanings → `<state dir>/review-queue.md`** — create the file with the Phase 0a columns as its table header if it doesn't exist. Fill `track`, `topic`, `question`, `answer`; assign `id` = max existing id + 1 (1 if empty), `created` = today, `reviewed` = today, `due` = tomorrow, `interval` = `1`, `streak` = `0`.
   - **Glossary → `<notes root>/Glossary.md`** — add the term if absent (`term`, crisp `definition`, `[[source]]`, A–Z position).
6. **Summary** — tell the user:
   - What was covered
   - Strengths identified
   - Gaps to work on
   - What was captured: how many meanings cards went to the review queue, and how many terms were added to `Glossary.md`
   - Recommended next topic/category

## Creating a New Learning Track

1. Ask for the track name (e.g. "Leadership", "Machine Learning", "Music Theory")
2. Brainstorm the initial set of categories and topics together
3. Create the Hub MOC from the `hub-moc` template. The track folder and category notes come later, during sessions.

Default to English for a new track. In an existing one, match the language of the Hub MOC.

## Skill Level Criteria

| Level | Meaning |
|-------|---------|
| `—` | Not yet assessed |
| `⏭️ skipped` | Demonstrated mastery in probing questions, no note needed |
| `beginner` | Significant gaps, needs foundational study |
| `intermediate` | Understands core concepts, gaps in advanced areas or practical application |
| `advanced` | Strong understanding, minor edges to refine |
