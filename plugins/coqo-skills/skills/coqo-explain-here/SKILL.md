---
name: coqo-explain-here
description: Explain the code the user is looking at in Coqo, and leave the explanation as notes on the lines it is about. Use when the user, in Coqo, asks "what does this do", "explain this" or "explain here" without naming the code. Needs the coqo-editor MCP tools; outside Coqo, say that Coqo isn't connected and ask which code they mean.
---

# Explain the code here

An example skill: replace it or add your own beside it.

1. Call `editor_context` (coqo-editor) to get the user's file, selection and cursor. If it returns nothing, ask which code they mean.
2. Read the surrounding code yourself (its callers and the types it uses) until you can say what it does, why, and what could go wrong.
3. Answer in the chat in a few sentences: what it does, then the one thing most worth knowing.
4. Leave the detail where it belongs: `annotate` a note on each range that needs one (an edge case, a hidden assumption, a surprising call), at most three notes. Each note is one or two sentences and names the lines it is about.
5. If something about the code is a decision only the user can make (a product rule, a value), don't guess: `ask_question` anchored to those lines.

If the coqo-editor tools aren't available, you're not in Coqo: give the explanation in the chat only.
