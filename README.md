# clankit

**Clanker + kit.** Clanker is what I call Claude Code around here; this is the
kit it carries — my portable setup: a personal plugin marketplace plus the
global `~/.claude` config needed to bootstrap a fresh machine.

Two layers:

- **`plugins/`** — a personal Claude Code plugin marketplace:
  `clankit-dev` (dev/work skills, hooks, and the session bootstrap that routes
  between them), `clankit-life` (personal-life skills), `tomito` (a mod
  driving the Tomito pomodoro app) and `mermaid-pane` (a mod showing the
  Mermaid diagrams in Claude's replies as images), installable independently
  per machine.
- **`home/`** — the `~/.claude` layer: global `CLAUDE.md`, a `settings.json`
  bootstrap template, and the [ccstatusline](https://github.com/sirmalloc/ccstatusline)
  status bar layout. Installed by `install.sh` as symlinks, so this repo stays
  the source of truth.

Shell config lives elsewhere: if Claude Code reads it, it belongs here; if the
shell reads it, it belongs in a dotfiles repo.

## New machine

The two layers install separately and update differently.

**Plugins** — add the marketplace from GitHub, inside Claude Code:

```
/plugin marketplace add mrgawrys/clankit
/plugin install clankit-dev@clankit
/plugin install clankit-life@clankit   # optional — personal-life skills
/plugin install tomito@clankit         # optional — macOS + the Tomito app
/plugin install mermaid-pane@clankit   # optional — needs mmdc; chafa inside Zellij
```

**The `~/.claude` layer** — needs a checkout, since `install.sh` symlinks into it:

```sh
git clone https://github.com/mrgawrys/clankit
clankit/install.sh
```

### Staying up to date

```
/plugin marketplace update clankit
```

Then restart the session. Plugin versions resolve to the marketplace's git
commit SHA, so every commit pushed to `master` is a new version — nothing to
bump, no release to cut.

For the `home/` layer, `git pull` in the checkout; the symlinks pick it up.

### Working on clankit itself

Point the marketplace at the working tree instead, so edits go live on save:

```
/plugin marketplace add ./clankit
```

A directory source *is* the checkout — no cached copy, no fetch step. The
tradeoff is that it never tracks GitHub: `/plugin marketplace update` has no
remote to pull from, so it reports success and changes nothing. Use this only
for the clone you're editing, never to install on another machine.

## What's in the plugins

### clankit-dev — dev/work skills

The skills aren't a pile of independent tools; most of them are stations on one
route. `clankit-dev/bootstrap.md` is injected into every session by a
`SessionStart` hook, and it does the routing: triage the ask, design it before
building it, write the spec, then ask how the work should be built and reviewed.
A multi-part ask can produce an overview instead, and each part gets designed
when work on it starts.

**The flow**

| Skill | Purpose |
|-------|---------|
| `brainstorming` | Required before building anything with more than one reasonable shape. One question at a time, then a spec to review |
| `writing-plans` | Turns an approved design into right-sized tasks that survive a context boundary — a fresh session, a subagent, another person |
| `handoff` | The mid-flight exit: `/handoff` freezes what this session knows — decided, done, in progress, next — to a file any agent resumes from |
| `executing-plans` | Builds from a plan or an approved spec: one subagent builds it all, a `simplify` pass cleans it up, and `/code-review` plus a check against the plan close out the finished branch — or inline, a diff per task |
| `vibe` | The other end of the dial: build it now, no plan, no gates — here or handed to one subagent |
| `autopilot` | The whole route unsupervised, in a git worktree → draft PR |
| `advisor` | A second opinion where a planner or builder would decide alone: when to ask, who answers while the user is away, what a ruling does and does not license |
| `advisor` (agent) | Dispatched as `clankit-dev:advisor` by the skill of the same name — reads the spec, plan and code itself and rules on one hard decision per call |

**Craft**

| Skill | Purpose |
|-------|---------|
| `receiving-code-review` | Verify review feedback on its merits instead of implementing it on reflex |
| `why` | "Why didn't you follow my rule?" gets an evidence-ranked causal analysis instead of an apology |

**Tools**

| Skill | Purpose |
|-------|---------|
| `create-pr` | Opens a draft PR: composes the body, decides which visuals the diff earns, and uploads them with nothing committed to the branch |
| `my-prs` | All open PRs you authored with real status (CI, reviews, conflicts, recent comments) → what-to-tackle-first recommendation |
| `visualize-code` | Modules and their dependencies as an interactive diagram — a PR, a plan, or a named subsystem |
| `screenshot` | Capture web pages via Playwright MCP, interactively driven |
| `qa-run` | A hands-on QA pass on a branch: planned scenarios, a subagent driving the real app, an illustrated HTML report. Costs a full run |

The plugin also ships Bash observability hooks (slow-call reporting, a watchdog
for calls that hang, context-usage reporting). Their dependencies and tunables
are in [`plugins/clankit-dev/README.md`](plugins/clankit-dev/README.md).

### clankit-life — personal-life skills

| Skill | Purpose |
|-------|---------|
| `learn` | Adaptive learning companion with spaced repetition; notes + review queues under `.learn/` by default, paths overridable via project CLAUDE.md |
| `writing-companion` | Listening-first journaling companion; surfaces connected notes using whatever search tools the project declares |
| `mock-interview` | Simulated coding, architecture and Q&A interview rounds, graded harshly, with confidence tracked per pattern; hands the gaps it finds to `learn` |
| `compress-text` | Prose read in glances — a meeting agenda, standup notes, runbook steps — cut to one line per item, background below a fold |
| `one-at-a-time` | A mode, on request: one topic per reply, plain words, one ask, until you say "normal" |
| `bake` | A mode for working stoned: few choices, no recommendations, plenty of riffing, and the work still gets done. Lasts across sessions until you say "normal", or 12 hours |

### tomito — the Tomito pomodoro, from Claude Code

A mod (function hooks) for the Tomito macOS app, through
its AppleScript commands:

- Typing while a focus session is idle or paused raises a band above the
  prompt: **Start** or **Not now**, which quiets every window for 5 minutes.
  Breaks never start on their own.
- The first check on a new day relaunches an idle or paused Tomito, back to a
  full session with none counted (it has no reset command).
- When focus ends, a band above the prompt offers **Start break** / **Skip break**.
- `/pomo start|pause|resume|stop|skip`, or `/pomo` for the time left.

The countdown itself sits in the status bar: `home/ccstatusline/tomito-status`
is a custom-command widget, refreshed every second by the template's
`statusLine.refreshInterval`.

### mermaid-pane — Mermaid diagrams as images

A mod that renders the ```` ```mermaid ```` blocks in Claude's replies with
`mmdc` and shows them: a floating pane inside Zellij (drawn by `chafa`), a pane
beside the chat elsewhere. `/mermaid` shows the last reply's diagrams again.
Details and requirements: [plugins/mermaid-pane/README.md](plugins/mermaid-pane/README.md).

## Two accounts on one machine

`install.sh` respects `CLAUDE_CONFIG_DIR`, so the kit can bootstrap a second,
independent config store with its own login:

```sh
mkdir -p ~/.claude-personal
CLAUDE_CONFIG_DIR=$HOME/.claude-personal ./install.sh
CLAUDE_CONFIG_DIR=$HOME/.claude-personal claude plugin marketplace add mrgawrys/clankit
CLAUDE_CONFIG_DIR=$HOME/.claude-personal claude plugin install clankit-dev@clankit
CLAUDE_CONFIG_DIR=$HOME/.claude-personal claude plugin install clankit-life@clankit
```

Switching stores automatically by directory is shell config, so it lives in a
separate dotfiles repo — `claude-accounts` there sets `CLAUDE_CONFIG_DIR` on
`cd`, for fish and zsh. Then `claude` + `/login` once in each store.

## Notes

- **`settings.json` is copy-once, not symlinked** — live settings accrue
  machine-specific state (granted permissions, hook wiring from installed
  tools). Fold anything worth keeping back into the template by hand.
- **No plugin here declares a `version`, deliberately.** Setting one pins the
  plugin to that string: users then get changes only when it's bumped, and
  pushing commits alone does nothing. Omitting it falls back to the commit SHA,
  which is what makes `master` the release channel. Don't add one.
- **`owner/repo` shorthand clones over SSH by default.** On a machine whose SSH
  key belongs to a different account than the one hosting this repo, set
  `CLAUDE_CODE_PLUGIN_PREFER_HTTPS=1` to clone over HTTPS instead.
