---
name: pr
description: Opens a GitHub pull request with a short description that explains why the change is needed and how it works.
argument-hint: "[ticket-id] [base branch]"
disable-model-invocation: true
disallowed-tools: Edit Write
---

# Open the pull request

Input: $ARGUMENTS

A reviewer should understand the change in under a minute, before opening the
diff.

## Step 1: Gather

1. Find the base branch: the one given, otherwise the repo default.
2. Check `git status`, the commits and the full diff against the base.
3. Read `.copium/<ticket-id>.md` if it exists, and the repo's pull request
   template if there is one.
4. Check whether a PR is already open for this branch. If so, say so and stop.

Stop and tell the developer if you are on the base branch, if there are
uncommitted changes, or if the diff holds secrets, debug code or unrelated
changes. Do not fix or commit anything yourself.

## Step 2: Find the why

Take the reason from the ticket, the notes or the commits. If it is not there,
ask: "Why is this change needed?" Never guess the reason from the diff.

## Step 3: Draft

Title: what changes, in the imperative, under 70 characters. Follow the
repo's convention for ticket ids and prefixes.

    ## Why
    The problem and who it affects. One to three sentences.

    ## How
    The approach and the key decision behind it. Two to four sentences or
    bullets. Say why this way, if another way was reasonable.

    ## Review notes
    Where to look closest, known risks, what was left out on purpose.
    Remove this section if there is nothing to say.

    ## Tested
    Only what was actually run, and the result.

- Aim for under 150 words. Do not list files or retell the diff.
- Plain words. No "robust", "seamless" or "comprehensive", and no emoji.
- If the repo has a template, use its headings and fit why and how into it.
- If the diff is too big to explain briefly, say so and suggest how to split.

## Step 4: Approve and open

1. Show the title, description, base branch and whether it will be a draft.
2. Stop. Wait for the developer to approve or change the text.
3. Push the branch if needed. Never force push.
4. Open it with `gh pr create`, passing the approved text unchanged.
5. Reply with the link. Do not merge, add reviewers or enable auto-merge
   unless asked.
