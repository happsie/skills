# coqo-skills

The `coqo-skills` plugin, one of the two plugins in the happsie/skills marketplace, holds general purpose skills that take work from idea to pull request, worked through [Coqo](https://github.com/happsie/coqo) where Coqo does a part better, and through the chat everywhere else. It is a port of the `happsie` plugin next to it (`plugins/happsie/`) and replaces it: a user installs one or the other. The repo's own `CLAUDE.md` covers the marketplace and the `happsie` plugin; this file covers `coqo-skills`. Paths below are from the repo root, where the commands are run.

## Layout

- `.claude-plugin/marketplace.json`: the marketplace, lists both plugins.
- `plugins/coqo-skills/.claude-plugin/plugin.json`: plugin name and version.
- `plugins/coqo-skills/skills/<name>/SKILL.md`: one skill per folder, with extra files in `assets/` when needed.
- `plugins/coqo-skills/evals/<case>/`: one eval case per folder, either `prompt.md` with `graders/*.md`, or a `case.yaml` with its graders inline when the case needs a `scaffold.sh` fixture. A case that runs "in Coqo" has `mocks/coqo-editor/`, a stand-in for Coqo's MCP server. Results land in `evals/results/`, which is ignored.
- `plugins/coqo-skills/docs/workflow.py`: generates the workflow flowchart. `plugins/coqo-skills/docs/workflow.svg` is its output and is shown in this plugin's README. The repo-level `docs/workflow.py` is the `happsie` chart, not this one.

## Keep the workflow flowchart up to date

The flowchart in this plugin's README must always match the skills. Update `plugins/coqo-skills/docs/workflow.py` and regenerate the picture in the same change whenever:

- a skill is added, removed or renamed
- a skill starts or stops handing off to another skill
- a skill's input, output file (`spec.md`, `plan.md`, `investigation.md`, `findings.md`, an ADR) or approval step changes
- a skill starts or stops using a coqo-editor tool, or uses it for something else (the sand-coloured lines with a diamond)
- the one-line summary of a skill in the chart is no longer true

Regenerate (plain Python, no dependencies):

```
python3 plugins/coqo-skills/docs/workflow.py
```

Never edit `plugins/coqo-skills/docs/workflow.svg` by hand. Look at the rendered picture before finishing (`rsvg-convert plugins/coqo-skills/docs/workflow.svg -o /tmp/workflow.png`, or `cairosvg`) and check that no text overlaps or runs outside its box; positions are set by hand in the script. Keep the three starting points: an idea with no ticket, a ticket or task that goes straight to `implement` (or to `quick-fix` when the change is small), and a problem with an unknown cause. Keep the three steps after the pull request as well: `revise` for review comments, Coqo review threads and failing checks, and `retro` and `cleanup` once it is merged. Don't replace it with Mermaid.

## Coqo and the fallback

- Every skill works in Coqo and outside it. `implement` owns the rule ("Working in Coqo"): how a skill knows it is in Coqo (the `coqo-editor` tools are there), that every step that uses a Coqo tool also says what to do without it, that the tools reach only the session's workspace roots, that anchors go only on lines that are the code the point is about, and that answers given in Coqo are written into the work's files. The other skills point to it and say only what they do differently.
- The fallback is the original happsie behavior: questions in the chat or with the host's question tool, a description in the chat, a plan approved in the chat. A user without Coqo must get the whole workflow, so never make a step depend on a Coqo tool without its fallback, and never make a skill talk about Coqo when it isn't there.
- Use a Coqo tool only where it does the job better: a question that lives at particular lines, a finding about particular lines, a design the developer should see in the code, a change the developer should read in order. Questions not about code, tickets, ADRs, glossary terms and approvals of a file stay in the chat, also in Coqo.
- Don't duplicate Coqo's built-in skills. `coqo-walkthrough` and `coqo-skeleton` ship with Coqo (`/coqo:walkthrough`, `/coqo:skeleton`) and own how a walkthrough and a skeleton are made. `deliver` and `strategic-design` name them and add only what this workflow needs (where to publish from, what goes in, what happens with the result). `coqo-orchestrate` ships with Coqo too and owns how a chat starts and follows agents in other worktrees; `home-repo` and `ticket-orchestrator` only point to it. Never name a skill here `coqo-walkthrough*`, `coqo-skeleton*` or `coqo-orchestrate*`.
- In Coqo the work moves to a chat in its worktree's workspace once the spec is approved, since Coqo checks a skeleton against the proposing session's working tree, and computes walkthroughs and their drift from the approved skeleton there. `implement` owns this ("Move to the worktree's workspace").

## Writing skills

- Frontmatter needs `name` (same as the folder) and `description`. The description decides when the skill triggers, so say what it does, list the phrases a user would say, say what it does in Coqo and that it works without Coqo, and say what it is not for.
- Skills are tracker and code host agnostic (Jira, GitHub, Linear, ...). No company-specific tools or names.
- Every skill that makes decisions has an "ask rule" section: no assumptions, and nothing is written to a tracker or pushed before the user approves.
- Care over speed, Coqo's principle 9: the moments where a person reads, decides and understands are the product. Never remove an approval, never make one a formality, never let the agent approve, answer or hurry a Coqo review (a skeleton, an anchored question, a walkthrough) for the developer, and never offer to skip a step "to save time". An approval in Coqo counts the same as one in the chat, and no more.
- No key hints. Never tell the user to press a key or a shortcut; say what to do ("open the worktree from the worktree switcher"), not how to type it.
- Refer to other skills by name in backticks, and reuse them instead of copying their rules. When a skill that others depend on changes (`refine`, `implement`, `ticket-creator`, `deliver`), read the skills that call it and fix what no longer fits.
- The spec and the plan live in one folder per piece of work. `refine` owns the rule ("Where the documents live"); the other skills name the two paths in a sentence and point to it. The same rule says that a folder named with a slug takes the ticket key once the work gets a ticket; `ticket-creator` does the rename.
- The acceptance criteria have ids (`AC1`, ...) from the spec on. `refine` gives them, and the spec check in `deliver` reports each one by its id. They live in `spec.md`: Coqo has no acceptance-criteria tool (it was removed, Coqo ADR 0065).
- The ticket says what the spec says. `refine` owns the rule ("Bring the ticket in line"): when an approved spec differs from its ticket, the developer chooses between an update, a comment or leaving it, and `ticket-creator` writes it ("An existing ticket"). `implement` does it again when the spec changes, and `deliver` checks it one last time.
- The glossary is the agreed domain language. `refine` owns the entry format and the rules for proposing and recording terms ("The shared language"); `strategic-design`, `implement`, `quick-fix`, `deliver` and `ticket-creator` enforce it. `home-repo/assets/glossary.md` repeats the entry format for seeding, so change both together.
- ADRs keep the decisions and the reasons for them. `adr` owns what gets one, the file format and where they live ("What gets an ADR"); `strategic-design` lists them in the plan and records them once it is approved, and `refine`, `quick-fix` and `deliver` check the work against them. An ADR seeded as `Inferred` binds nothing until the developer confirms it; `refine` and `strategic-design` ask when work relies on one, and `adr` records the answer ("Confirming an inferred ADR"). `home-repo/assets/adr-template.md` repeats the template for seeding, so change both together.
- The design is a skeleton in Coqo. `strategic-design` owns how this workflow uses it ("The skeleton in Coqo"): `plan.md` keeps the why and names the skeleton, the skeleton review is the plan's approval (after a refactor, the feature's part of it), and a change of shape later is a new revision. The skeleton is a map with steps on Coqo's code graph, with no code but signatures (Coqo ADR 0064): approving writes nothing, the build writes the code keeping each box's name, place and signature, and `deliver`'s walkthrough names the skeleton's ids and fixes or explains the drift Coqo reports.
- Keep the main context small. Skills hand the heavy reading and building to subagents with a clean context (`refine` for code reading, `strategic-design` for mapping the change and for the refactor, `implement` for each feature step, `investigate` for digging, `deliver` for the check), and the main thread holds the spec, the plan and the reports. `implement` owns the rule ("Keep the context small"). A subagent can't ask the user, so it returns its question to the main thread, which passes it on unanswered, in Coqo as an anchored question when it is about particular lines. Coqo tools are called by the main thread, not by subagents.
- The files carry the state, so the context can be cleared. `implement` owns the rule ("Clear the context"): the points where a clear is always offered, the signs that one is needed, what a safe point is, the prompt the developer is given to paste into the new session, and how that session finds its place from the files ("Pick up from the files"). `refine`, `strategic-design`, `investigate`, `deliver` and `revise` follow it when they run on their own. Whatever a skill gets approved in the chat or in Coqo, or learns that a later step needs, has to end up in a file (`plan.md` holds the scenarios, the skeleton's id, the notes from the build, the worktrees and the pull requests), or a clear loses it.
- Code is written in one git worktree per piece of work, shared by every step, so the developer's checkout is left alone. `implement` owns the rule ("Work in a worktree"); `strategic-design`, `quick-fix` and `deliver` follow it. Not one worktree per subagent: the steps run in order on one branch. Nothing is written in the checkout, and that includes a glossary that is a tracked file in the repo. `investigate` experiments in a throwaway worktree of its own, at the commit the problem shows on, and removes it when it is done. The work's worktrees and branches are removed by `cleanup` once the work is merged or dropped, never by the skills before it. `cleanup` keeps the work's folder, since `retro` reads it.
- `quick-fix` is the short path for a small, local change. It drops the question rounds, the plan, the skeleton and the subagents, and keeps every standard: the ask rule, the glossary, the ADRs, test first, the coding standards, the worktree, the findings log and the checks in `deliver`. It owns the list of what counts as a quick fix ("What counts as a quick fix") and hands over to `implement` when a point on it fails. A standard added to `implement` belongs in `quick-fix` too.
- `deliver` owns the two independent checks (the spec check and the code review, each in its own fresh subagent) and the description of the change the developer approves the code from ("Describe the change"), which is a walkthrough in Coqo. `implement`, `quick-fix` and `revise` run `deliver` instead of checking the work themselves.
- The non-functional requirements (security, performance, failure, observability, rollout and rollback, dependencies) are cross-checked in `refine`, which owns the list (its step 3) and the spec section. `strategic-design` puts them in the plan's steps, `quick-fix` requires every one to be "no change" and says so in its short spec, and `deliver` checks them.
- The rules don't end at the pull request. `revise` handles review comments, Coqo review threads and failing checks: it sorts them with the developer, makes the fixes under the rules of the skill that built the work (`implement` or `quick-fix`) and sends the result back through `deliver`. Work that changes several repos has one pull request per repo, and `deliver`, `revise`, `retro` and `cleanup` handle them as a set.
- `findings.md` is the log of what went wrong in a piece of work. `retro` owns the format and who writes to it ("The findings log"); `deliver`, `implement`, `quick-fix`, `strategic-design` and `revise` append to it. `retro` turns it into lessons and puts each one where it is enforced: a check a machine runs, the coding standards, the glossary (through `refine`'s rules), an ADR (through `adr`) or the repo's agent instructions.
- Write in plain, direct English and explain why a rule exists. Match the tone of the existing skills.

## Before finishing a change

- Run `claude plugin validate .`.
- When a skill's behavior changed, run the evals for it, on Sonnet and never on Fable. `--ablation none` makes the "skill fired" graders count, `--no-publish` keeps the report local, `--scaffold` builds the fixtures of the cases that have a `scaffold.sh` (only these files, which this repo wrote), and the deliver case needs Bash:

  ```
  claude plugin eval plugins/coqo-skills --model sonnet --ablation none --no-publish --scaffold --allow-tools Bash
  ```

  Each case runs three times by default; `--runs 1` and `--case <name>` keep a check cheap. The runs have no tracker and no real Coqo (the coqo-editor server is a stand-in whose questions stay unanswered), so the evals check routing, the template, which tool a question goes through, and that the reply stops for approval. A failure worth fixing in a skill gets a case here.
- Bump `version` in `plugins/coqo-skills/.claude-plugin/plugin.json` when a skill is added or its behavior changes. Installed plugins only update when the version changes.
- Update this plugin's README (`plugins/coqo-skills/README.md`) if install steps, layout, the workflow or the tools a skill uses changed.
