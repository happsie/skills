# coqo-skills

[Claude Code](https://docs.claude.com/en/docs/claude-code/overview) skills that take work from an idea to a checked pull request, and do it through [Coqo](https://github.com/happsie/coqo) where Coqo does it better: questions pinned to the code they are about, findings as notes on their lines, the design as a skeleton you review in the code, and the change as a walkthrough you replay step by step.

They work without Coqo too. Each skill checks whether Coqo's `coqo-editor` tools are there, and when they aren't it does the same step in the chat: questions in the chat or with Claude Code's question tool, a plan you approve in the chat, a written description of the change. So this library is a full replacement for the [happsie skills](https://github.com/happsie/skills) it was ported from, on any machine.

It is a plugin in the [happsie/skills](https://github.com/happsie/skills) Claude Code **plugin marketplace**, next to `happsie`. Coqo never installs anything into your Claude Code configuration: you add it yourself.

## Install

Install **one** of the two libraries, this one or `happsie`, not both. They have the same skills under the same names, and two descriptions for each would compete for the same requests. If you have `happsie` installed, remove it first:

```
/plugin uninstall happsie@happsie-skills
```

Then, in Claude Code:

```
/plugin marketplace add happsie/skills
/plugin install coqo-skills@happsie-skills
```

The skills show up in every Claude Code session, Coqo's chats included (Coqo's Claude sessions load your own plugins). Update later with `/plugin marketplace update happsie-skills`.

If you installed it from the old `happsie/coqo-skills` marketplace, remove that first with `/plugin uninstall coqo-skills@coqo-skills` and `/plugin marketplace remove coqo-skills`.

## Workflow

How the skills fit together. `implement` runs `refine`, `strategic-design`, the build and `deliver` in order, and each of them also works on its own. `quick-fix` is the short path for a small, local change: a short spec, one approval, a test first, then the same checks in `deliver`. `deliver` has two fresh subagents look at the diff, one against the spec and one as a code reviewer, and describes the change (how it changed, what happens when it is deployed, whether it can be reverted) before you approve the code. After the pull request is open, `revise` handles review comments and failing checks under the same rules, and once it is merged `retro` turns what was found along the way into lessons for the coding standards, the glossary and the ADRs, and `cleanup` removes the worktrees and branches the work left behind. The code is written in a git worktree per piece of work, so your own checkout stays free while it builds.

The spec, the plan and the findings are files, so a long piece of work doesn't depend on one long conversation. At each approval, and whenever the context is getting full, the skills say that it is a good time to clear it and give you the prompt to paste into the new chat, which picks the work up from the files.

![Workflow flowchart](docs/workflow.svg)

### In Coqo

The steps and the approvals are the same; where they happen changes.

- **Questions sit at the code.** `refine` asks its questions about the code with `ask_question`, anchored to the lines each one affects, so you answer with the code in view. Questions that aren't about lines (why, scope, a glossary term) stay in the chat.
- **You can follow along.** Each stage sets the chat's status line ("Refining", "Designing the skeleton", "Building step 2 of 4", "Delivering"), and the spec check reports each acceptance criterion by its id.
- **The work gets its own worktree, and its own chat.** Once the spec is approved, the worktree is made and shows in the project's worktree switcher. The rest of the work runs in a new chat there: Coqo checks the skeleton, computes the walkthrough and compares the build with the approved skeleton in the chat's own workspace.
- **The design is a skeleton.** `strategic-design` proposes the feature with `propose_skeleton`, following Coqo's `coqo-skeleton` skill: a map on Coqo's code graph of the symbols it changes and adds (with their signatures), the calls it adds or removes, and each one's logic as short steps in plain words, with no other code. You answer its decisions, comment on or edit its steps, boxes and links, and approve it. Approving writes nothing; the build writes the code to the approved map, and the walkthrough shows where it drifted from it. `plan.md` keeps the reasons and names the skeleton.
- **The change is a walkthrough.** `deliver` puts each reviewer finding on its lines with `annotate`, and publishes the reader's path through the change with `publish_walkthrough`, following Coqo's `coqo-walkthrough` skill. You still approve the code explicitly before anything is pushed.
- **Review threads get answers in place.** Comments you send from Coqo's diff view go through `revise`, and each thread gets one reply with `reply_to_review` once it is done.

Coqo's principle is care over speed: the moments where you read, decide and understand are the point. No skill here skips an approval, presents one as a formality, or answers a question or approves a skeleton for you.

## The tools the skills use

In Coqo's sessions the tools are named `mcp__coqo-editor__<tool>`:

| Tool | What it does | Used by |
|---|---|---|
| `editor_context` | The user's current file, selection and cursor, and the workspace's roots | `investigate` ("this", "here"); `strategic-design` and `deliver` check which workspace they are in |
| `editor_reveal` | Show the user some code: open the file and scroll to the lines | `quick-fix` (the fix), `investigate` (the cause) |
| `ask_question` / `await_answer` | Ask the user a question anchored to specific lines, and wait for the answer | `refine`, `quick-fix` (one at most), `implement` (a build question about lines), `strategic-design`, `investigate`, `revise` |
| `annotate` | A non-blocking note on lines | `deliver` (the reviewers' findings), `investigate` (the cause and the evidence) |
| `set_status` | What the agent is doing now | every skill that builds or checks |
| `publish_walkthrough` | Publish a code walkthrough that Coqo replays step by step | `deliver` |
| `reply_to_review` | Reply to a thread of a Coqo review | `revise` |
| `propose_skeleton` | Propose a change's skeleton (a map of the symbols it changes and adds, with steps) for the user's review; the outcome comes as their next message | `strategic-design` |

The schemas are MCP resources, for example `coqo://schemas/walkthrough.json`. Without these tools, every row above has a fallback in the chat.

## Coqo's built-in skills

Coqo ships its own skills with the editor: `coqo-walkthrough` (`/coqo:walkthrough`), from Coqo 0.1.2 `coqo-skeleton` (`/coqo:skeleton`), and `coqo-orchestrate`, with which a chat in Coqo's Home starts and follows agents in other projects' worktrees. They are versioned with Coqo's tools and live in the [coqo repo](https://github.com/happsie/coqo/tree/main/integrations/claude-code/coqo-plugin), not here. `deliver` and `strategic-design` follow them by name instead of repeating their rules. `home-repo` and `ticket-orchestrator` point to `coqo-orchestrate` for work that can run side by side. Don't reuse their names for a skill in this plugin: nothing starting with `coqo-walkthrough`, `coqo-skeleton` or `coqo-orchestrate`.

## Add a skill

Skills live in `plugins/coqo-skills/skills/`. Create `plugins/coqo-skills/skills/<name>/SKILL.md` with `name` and `description` frontmatter. It shows up as `coqo-skills:<name>`. Say what it does in Coqo and what it does without Coqo (`implement`'s "Working in Coqo" has the rules), add it to `plugins/coqo-skills/docs/workflow.py` and regenerate the flowchart, and bump `version` in `plugins/coqo-skills/.claude-plugin/plugin.json` (see this plugin's `CLAUDE.md`).

## Develop locally

From the repo root:

```
claude plugin validate .
/plugin marketplace add /path/to/this/repo
```

The evals are in `plugins/coqo-skills/evals/`; this plugin's `CLAUDE.md` says how to run them. The cases that run "in Coqo" use a stand-in for the `coqo-editor` server, so they need no Coqo.

## Licence

Apache-2.0
