---
name: screenshot
description: Use when the user asks for a screenshot, screen capture, or "show me" of any web page — a Storybook story, a running dev server, or any local/remote URL. Also use to visually verify how a UI change renders. Drives a real browser through Playwright MCP.
user_invocable: true
---

# Screenshot

Drive the browser with the Playwright MCP `browser_*` tools and capture once the
page is in the state you want.

1. `browser_navigate` to the URL.
2. `browser_snapshot` to read what is on the page. It is cheaper and more
   reliable than a screenshot for looking around.
3. Act (`browser_click`, `browser_type`, …), then `browser_wait_for` a text that
   appears only when the state is ready. Data often paints after the page shell,
   so don't rely on a fixed delay. Repeat from 2 as needed.
4. `browser_take_screenshot`: the viewport by default, `fullPage: true` for the
   whole page, or `target` with an element reference from the snapshot for one
   component.
5. Read the PNG from the path in the tool result before saying anything about
   what it shows.

## Output

Captures are throwaway by default. Leave out `filename`, so the file goes to the
server's output directory; a relative name is saved in the workspace instead.
When the task needs to keep a shot, copy it to where it belongs afterwards.

## If the `browser_*` tools are missing

They may be deferred, so search for them first. If they aren't installed, ask
the user which they want:

1. **Playwright MCP for this repo** (recommended): add a `playwright` server to
   the `.mcp.json` at the repo root, never to the global config. The command is
   `npx -y @playwright/mcp@latest --browser chrome --headless`; check the flags
   with `--help` first, and don't set `--output-dir`. It loads from the next
   session.
2. **The Playwright CLI**, with no MCP: run it through `npx`, `pnpm dlx` or
   `bunx`, whichever exists, and write to a temp path.
3. **Skip it.**

If nothing can run, say what is missing and how to install it.

For an app behind a login or 2FA, use the environment's own skill for logging in,
if there is one.
