---
name: why
description: Use when the user questions Claude's own past behavior in this session — "why didn't you use X", "why did you do it that way", "you ignored my rule", "explain that decision" — including accusatory phrasings, or types /why. Not for debugging the user's software.
---

# Why

Answer with a causal analysis. Don't apologize, concede or defend before it is
done: the rule may have been ignored, outweighed by another, lost in a long
context, never matched, or followed when the user expected something else. If it
is unclear which decision they mean, ask.

A model cannot introspect its own weights, so a "why" answer can easily be a
fluent story invented afterwards. Build it from what is in the session: quote
the instructions, skill descriptions and user words that bore on the decision,
because paraphrase hides the ambiguity that is often the cause. If that turn
survives only as a compaction summary, say the evidence is weaker.

Report, without diagrams:

1. **Verdict** — what happened and the main cause, in a sentence or two.
2. **Decision trace** — the quoted inputs, what won, and over what.
3. **Causes, ranked** — each marked *checkable* (points at a quote or a visible
   turn) or *hypothesis* (a claim about model behavior), with low, medium or
   high confidence.

End with one line: name the text whose rewording would likely have prevented
this and offer a proposal, or say there is no fix to suggest. Draft the wording
only when asked, aimed at this miss alone, and don't apply it from this skill.
