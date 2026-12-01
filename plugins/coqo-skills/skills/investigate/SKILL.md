---
name: investigate
description: Find the cause of a problem when nobody knows it yet. Pins down the symptom, collects evidence, tests hypotheses one at a time, and ends with either a proven cause and a way to reproduce it, or an honest account of what was ruled out. Never fixes anything. If the problem has no ticket yet, it ends by drafting one through ticket-creator. In Coqo it starts from the code the user is looking at when they say "this" or "here" (editor_context), leaves the cause and the evidence as annotate notes on the lines, shows the cause with editor_reveal, and puts the summary in the chat; elsewhere all of it goes in the chat. Use when the user says "investigate this", "why is this happening", "why is this slow", "this fails sometimes", "it's flaky", "I can't reproduce this", "find the root cause", "debug this", "what is going on with X", or when the implement skill can't get a bug to reproduce. Not for bugs with a known cause; those go straight to implement.
---

# Investigate

A fix for a guessed cause is worse than no fix: the real problem stays, and now something else has changed too. This skill finds the cause and proves it. Fixing is a separate step, done with the `implement` skill once the cause is known.

This skill changes nothing that lasts. It may add logging, write throwaway scripts and run experiments locally, in a worktree made for the investigation and never in the developer's checkout, and it removes all of it before finishing. It commits nothing. The only file it leaves behind is `investigation.md`.

## The ask rule

No assumptions. Ask the developer when the symptom is unclear, when you need access you don't have, and before any experiment that could affect something shared: writing data, restarting a service, putting load on an environment other people use. Reading code, logs, metrics and data, and experimenting on your own machine, need no permission.

A cause is never assumed either. Until it is proven it is a hypothesis, and it is called that in everything you write, a note in Coqo included.

## In Coqo

This skill works in Coqo and outside it; the `implement` skill owns the rules for both ("Working in Coqo"). You are in Coqo when the `coqo-editor` tools (`mcp__coqo-editor__<tool>`) are available. They may be deferred, listed by name only: search your tools for `coqo-editor` and load them before you decide they aren't there. Read `implement`'s section when this skill runs on its own; without the tools, do what the step says for outside Coqo and don't mention Coqo. In Coqo:

- **"This", "here", "the selection".** When the developer points at code without naming it, call `editor_context` first and start from their file, selection and cursor, instead of guessing which code they mean.
- **Questions about particular code** ("is this value meant to be in minutes?", "is this path still used?") are an `ask_question` anchored to those lines. Questions about the symptom, the environment or access go in the chat.
- **Status.** "Investigating: collecting evidence", "Investigating: hypothesis 2 of 5" (with `progress`), "Investigating: waiting for you" (`blocked`) when an experiment needs a go-ahead, and `done` with the outcome.
- **Findings on the lines, in step 6.** See there. They are anchored only where the lines on disk in the session's workspace are the code that was investigated. A note in the investigation's worktree would point at nothing once it is removed, and a note on checkout lines that differ from the commit that runs would pin the evidence to the wrong code.

## Where the notes live

Notes go in `investigation.md`, in the same folder the other skills use for this work: `work/<key-or-slug>/` in a home repo (the current directory's `CLAUDE.md` says it is one), otherwise `.implement/<key-or-slug>/` at the root of the repo, kept out of git through `.git/info/exclude`. If the file already exists, read it and continue from there.

Update it as you go, not at the end. An investigation often outlasts a session, and what has been ruled out is the most expensive thing to lose.

That also makes a long investigation safe to clear the context on. Once the last result is recorded and no experiment is running, recommend it when the context shows that it is full, and give the prompt that runs this skill on the same work again. The `implement` skill owns the rule ("Clear the context").

## Look at the code that runs

A problem happens in one version of the code: what is deployed where it shows, a release, or what the developer has on their machine. The checkout in front of you may be ahead of that version, behind it, on another branch or full of uncommitted changes. A cause found in code that is not the code running is not a cause.

- **Find the commit.** In step 1, find out which version shows the problem and resolve it to a commit: a deploy record, a release tag, an image tag, a version the service reports. Write it in `investigation.md`. If nobody can say, ask before going on. Don't take the checkout's commit for it.
- **Read at that commit.** `git show <commit>:<path>` reads a file without touching the checkout. When the checkout is at that commit and the files on the path have no uncommitted changes, reading it directly is the same thing.
- **Experiment in a worktree.** The first time an experiment needs a changed file (a log line, a component switched off, a config value), make a worktree at that commit: `worktrees/<repo_name>-investigate/` in the work's folder, detached and with no branch, since nothing is committed. Set it up the way `implement` describes ("Work in a worktree"): how the folder is kept out of git, the install step, the untracked files it needs. Write its path in `investigation.md`. Every change, every script inside the repo and every subagent that changes something works there, and so does `git bisect`, which moves the worktree's commit. The checkout is only read, so the developer can keep working in it and no experiment gets mixed up with their uncommitted changes.
- **If it only shows in the developer's checkout,** with their uncommitted changes, that is where the problem lives. Read it there. Before changing anything in it, ask, and say exactly what you will change and how it is undone.

Note what `git status` shows in the checkout before the first experiment, so step 6 can check that it still shows the same.

## Keep the thread, hand off the digging

An investigation is one line of reasoning: each result decides what to look at next. That line stays with you, and so do the hypothesis list and `investigation.md`. What fills the context is the digging: searching logs, reading through a code path, running an experiment and wading through its output. Give that to subagents, so your context is still clear when the tenth hypothesis comes up.

- Give each subagent one question it can answer by looking: "what differs between these failing requests and these working ones", "what does this path do with a missing value", "run this experiment and report what comes out".
- For an experiment, say what to run and what to record. Don't tell it which result you hope for. To test a hypothesis, ask it to look for what would disprove it. An agent that is handed a theory tends to confirm it.
- Ask for the raw evidence along with the answer: the log lines, the output, `file:line`. A conclusion without them is one more claim to check.
- The ask rule holds for them too. A subagent never runs an experiment that could affect something shared; that goes through you to the developer first.
- They change files only in the investigation's worktree, never in the checkout. You still check both in step 6.

Don't hand off the thinking. Forming the hypotheses, choosing the next test and judging whether a cause is proven are yours, and you check the evidence a subagent returns before you record it as confirmed or ruled out.

## 1. Pin down the symptom

Write down, and ask for what is missing:

- **Expected and actual.** What should happen, and what happens instead. Exact error text, numbers and timings, not "it's broken" or "it's slow".
- **Where and who.** Which environment, which users, accounts or data. Everyone, or some?
- **Which version.** The commit that runs where the problem shows ("Look at the code that runs").
- **When.** Since when, how often, at what times. Always, or sometimes?
- **What it was like before.** Did it ever work? What is the last time it is known to have worked?

Separate what someone observed from what someone concluded. "The export times out" is an observation. "The database is slow" is a conclusion, and may be wrong.

## 2. Collect evidence before theories

Look first. A theory formed early decides what you look at afterwards.

- Logs, traces and metrics around the times it happened. Compare a failing case with a working one.
- What changed near the time it started: commits, deploys, config, dependencies, data volume, traffic, infrastructure.
- The code path from the entry point down, read as it is, not as it is supposed to work.
- Earlier tickets and incidents with the same symptom.

Try to reproduce it, on the smallest setup that shows it. Note exactly what you did and what came out, also when it doesn't reproduce: that is evidence too.

Build a timeline of what is known. The differences between working and failing cases (time, user, data, version, environment) are where the cause is.

## 3. List hypotheses

Write down every explanation that fits the evidence, not only the first one. For each:

- What else would be true if this were the cause.
- What would be true if it were not.
- The cheapest test that tells the two apart.

An explanation that no test could contradict is not a hypothesis yet; sharpen it. Order the list by how likely each is and how cheap it is to test. A cheap test of an unlikely cause often goes before an expensive test of a likely one.

Post the list before testing. The developer often knows something that removes half of it.

## 4. Test one thing at a time

- Change one thing per experiment. Two changes at once tell you nothing about either.
- Say what result you expect before you run it. A result you didn't predict is information; don't explain it away.
- Record each result in `investigation.md` as **confirmed**, **ruled out** or **inconclusive**, with the output that shows it.
- When there is no good hypothesis, cut the problem in half instead of thinking harder: `git bisect` between a working and a failing version, half the input, half the components switched off.
- For something that happens only sometimes, don't run it until it happens to pass or fail. Find what differs between the runs: timing, order, shared state, data, load.

When the list runs out, go back to step 2 for more evidence rather than inventing less likely stories. If two rounds bring nothing new, stop and tell the developer where things stand and what access or information would help.

## 5. Prove it

A cause is proven when both of these hold:

- You can make the problem appear and disappear on demand by controlling that one thing.
- It explains every part of the symptom from step 1, including the when and the who. If it explains the error but not why it started last Tuesday, there is more to find.

When the problem can't be reproduced at all, the bar is evidence that shows the cause directly, such as a log line or a trace of it happening. Say that this is the basis.

A story that merely fits is not proof. If that is all there is, report it as the leading hypothesis and say what would confirm it.

## 6. Clean up and report

Remove the investigation's worktree (`git worktree remove --force <path>`; everything in it was an experiment), and whatever else the experiments created outside the work's folder: scripts, config, local data. Check with `git worktree list` that it is gone, and with `git status` that the developer's checkout shows what it showed when you started.

Finish `investigation.md` and post it in the chat:

- **Symptom:** from step 1, with the commit it was investigated at.
- **Cause:** what it is, with `file:line` and the evidence. Or **Not found**, with the leading hypotheses and what would confirm each.
- **How to reproduce:** exact steps, or why it can't be done.
- **Ruled out:** each hypothesis that was tested and what disproved it.
- **Open questions:** what is still unexplained.
- **Next step:** a recommendation. Usually to fix it with `implement`, which starts from the reproduction as its failing test. Sometimes that the cause lies outside the code, or that it isn't worth fixing.

In Coqo, put the findings on the code and keep the chat to the summary:

- **The cause**, when it is proven: an `annotate` note on its lines with `severity: "warning"`, saying what goes wrong there, the evidence in a sentence (the output, the log line), and the path of `investigation.md`. Then `editor_reveal` those lines, once, so the developer sees the cause in place.
- **The evidence that matters**, at most a few notes with `severity: "info"`: the line that shows the difference between a failing and a working case, the place a ruled-out hypothesis pointed at and why it is ruled out (so nobody suspects it again).
- **A cause that is not found** gets no warning note. The leading hypotheses can have an `info` note each, worded as hypotheses.
- **In the chat**, `investigation.md` as above, with each note's `file:line` where it applies. It is still the full record; the notes point into it, they don't replace it.

Outside Coqo, or where the lines are not the code that was investigated (see "In Coqo"), the chat and `investigation.md` hold all of it.

## 7. Get it into the tracker

Findings that live only in a chat and a local file are lost to everyone else.

- **No ticket exists for the problem:** run the `ticket-creator` skill with `investigation.md` as input. It drafts the ticket and creates it once the developer approves. Do this also when the cause wasn't found, so what was ruled out isn't investigated twice. Skip it only if the developer says no ticket is needed. Once the ticket exists, `ticket-creator` renames the work's folder to its key (`refine`, "Where the documents live"), so the skill that fixes the problem finds `investigation.md`.
- **A ticket exists:** draft a short comment with the cause, how to reproduce it and the recommended next step, and ask before posting it.

Don't start on the fix. The developer decides what happens next.
