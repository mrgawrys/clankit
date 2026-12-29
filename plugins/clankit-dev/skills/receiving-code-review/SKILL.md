---
name: receiving-code-review
description: Use when receiving code review feedback, before implementing suggestions, especially if feedback seems unclear or technically questionable
---

# Receiving code review

Check each point against the code before acting on it. The reviewer may lack
context: look for the reason behind the current implementation, and for whether
the suggested feature is used at all. If you can't verify a point, say what you
would need.

- **Clarify unclear items first**, before building anything they might be
  related to.
- **Decline with reasons** when a point is wrong for this codebase. If you turn
  out to be mistaken, say so in a sentence and implement it.
- **Ask the user** before following feedback that conflicts with a decision they
  made.
- Implement one item at a time and test each. Report what changed, without
  praise or thanks.

Post on GitHub only as the user's own rules allow. Reply to an inline comment in
its thread, not as a top-level PR comment:
`gh api repos/{owner}/{repo}/pulls/{pr}/comments/{id}/replies`.
