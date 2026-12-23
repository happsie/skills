# skills

Skills library for Claude Code, packaged as a plugin marketplace.

## Install

```
/plugin marketplace add happsie/skills
/plugin install happsie@happsie-skills
```

Update later with `/plugin marketplace update happsie-skills`.

The marketplace has a second plugin, [`coqo-skills`](plugins/coqo-skills/README.md): the same skills, worked through [Coqo](https://github.com/happsie/coqo)'s editor tools where Coqo is there and through the chat everywhere else. Install **one** of the two, not both: they have the same skills under the same names, and two descriptions for each would compete for the same requests.

```
/plugin install coqo-skills@happsie-skills
```

[`copium`](plugins/copium/README.md) is a separate, smaller plugin for when you want to write the core yourself: four skills that find the entry point, test against the requirement, replicate your pattern and open the pull request. They only start when you call them, so it can be installed next to either of the others.

```
/plugin install copium@happsie-skills
```

## Workflow

How the `happsie` skills fit together (`coqo-skills` has [its own chart](plugins/coqo-skills/README.md#workflow)). `implement` runs `refine`, `strategic-design`, the build and `deliver` in order, and each of them also works on its own. `quick-fix` is the short path for a small, local change: a short spec, one approval, a test first, then the same checks in `deliver`. `deliver` has two fresh subagents look at the diff, one against the spec and one as a code reviewer, and describes the change (how it changed, what happens when it is deployed, whether it can be reverted) before you approve the code. After the pull request is open, `revise` handles review comments and failing checks under the same rules, and once it is merged `retro` turns what was found along the way into lessons for the coding standards, the glossary and the ADRs, and `cleanup` removes the worktrees and branches the work left behind. The code is written in a git worktree per piece of work, so your own checkout stays free while it builds.

The spec, the plan and the findings are files, so a long piece of work doesn't depend on one long conversation. At each approval, and whenever the context is getting full, the skills say that it is a good time to clear it and give you the prompt to paste into the new session, which picks the work up from the files.

![Workflow flowchart](docs/workflow.svg)

## Add a skill

Skills live in `plugins/happsie/skills/`. Create `plugins/happsie/skills/<name>/SKILL.md` with `name` and `description` frontmatter. It shows up as `happsie:<name>`. Add it to `docs/workflow.py` and regenerate the flowchart (see `CLAUDE.md`).

## Add a plugin

Create `plugins/<plugin>/.claude-plugin/plugin.json` and list it in `.claude-plugin/marketplace.json`.

## Develop locally

```
claude plugin validate .
/plugin marketplace add /path/to/this/repo
```
