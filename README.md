# coqo-skills

[Claude Code](https://docs.claude.com/en/docs/claude-code/overview) skills for working inside [Coqo](https://github.com/happsie/coqo). They use the `coqo-editor` MCP tools that Coqo gives its own Claude sessions: anchored questions, notes on code, reveal, walkthroughs and skeletons.

This repo is a Claude Code **plugin marketplace**. Coqo never installs anything into your Claude Code configuration: you add it yourself.

## Install

In Claude Code:

```
/plugin marketplace add happsie/coqo-skills
/plugin install coqo-skills@coqo-skills
```

The skills then show up in every Claude Code session, including Coqo's chats. In a session outside Coqo they can't reach the editor, and they say so.

To update, run `/plugin marketplace update coqo-skills`.

## Coqo's built-in skills

Coqo ships its own skills with the editor (`/coqo:walkthrough` today, `/coqo:skeleton` soon), versioned with Coqo's tools. They live in the [coqo repo](https://github.com/happsie/coqo/tree/main/integrations/claude-code/coqo-plugin), not here. This repo is for skills on top of them. Don't reuse their names: anything starting with `coqo-walkthrough` or `coqo-skeleton`.

## The tools a skill can use

In Coqo's sessions the tools are named `mcp__coqo-editor__<tool>`:

| Tool | What it does |
|---|---|
| `editor_context` | The user's current file, selection and cursor |
| `editor_reveal` | Show the user some code: open the file and scroll to the lines |
| `ask_question` / `await_answer` | Ask the user a question anchored to specific lines, and wait for the answer |
| `annotate` | A non-blocking note on lines |
| `set_status` / `set_acceptance_criteria` | What the agent is doing now, and what "done" means |
| `publish_walkthrough` | Publish a code walkthrough that Coqo replays step by step |
| `reply_to_review` | Reply to a thread of a Coqo review |
| `propose_skeleton` | Propose a change's skeleton (shape and flow) and wait for the user's approval (coming in Coqo 0.1.2) |

The schemas are MCP resources, for example `coqo://schemas/walkthrough.json`.

## Adding a skill

1. Add a folder under `plugins/coqo-skills/skills/<skill-name>/` with a `SKILL.md`: YAML front matter with `name` and `description`, then the instructions. The description decides when Claude uses the skill, so say when to use it and when not to.
2. Bump `version` in `plugins/coqo-skills/.claude-plugin/plugin.json`.
3. Push, then run `/plugin marketplace update coqo-skills` in Claude Code.

`coqo-explain-here` is an example: keep it, change it or delete it.

## Licence

Apache-2.0
