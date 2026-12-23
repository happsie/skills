# copium

For acute "looks fine to me". Four Claude Code skills that handle the searching, the testing, the repetition and the pull request. You write the core yourself.

## Install

```
/plugin marketplace add happsie/skills
/plugin install copium@happsie-skills
```

## Workflow

The skills only start when you call them.

1. **Find**, `/copium:find`: shows where in the flow to hook in and what to consider. It gives no solution. Try writing down your own guess first, and read the code it points to. Skip it in code you already know by heart.
2. **Write**: no skill, on purpose. This one is yours.
3. **Test**, `/copium:test`: starts from the requirement and the edge cases, not from what your code happens to do. You approve a short list before anything is written.
4. **Replicate**, `/copium:replicate`: for boilerplate and the same change in many places. Write two examples yourself, the simplest case and the trickiest one. Whatever does not fit the pattern comes back to you.
5. **Open PR**, `/copium:pr`: drafts a short why and how, and opens the pull request on GitHub once you approve. Needs the GitHub CLI, `gh`, signed in.

Notes are kept in `.copium/` in the project. Add the folder to `.gitignore` if they should stay out of the repo.

## While you write

A plugin can't add to your `CLAUDE.md`, so put this in `~/.claude/CLAUDE.md` yourself. It lets Claude answer questions without taking over. It is an instruction, not a hard stop, so say no if it still wants to edit.

```markdown
## How I work

- I write the code. Do not change any files unless I explicitly ask you to
  or run a skill that does.
- When I ask a question: explain, point to file and line, and challenge my
  solution if you see a problem.
- When I ask for code: stick to exactly the piece I asked for.
- Ask before introducing a new abstraction, layer or dependency.
```
