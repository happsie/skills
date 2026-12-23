---
name: replicate
description: Repeats a pattern the developer has already coded in more places and reports everything that deviates.
argument-hint: "[example files or commit] [where to repeat it]"
disable-model-invocation: true
---

# Replicate the pattern

Input: $ARGUMENTS

The developer has set the standard in code. Follow it, do not improve it.

## Step 1: Understand the pattern

1. Read the examples, ideally one simple and one tricky case. If there is only
   one, say what you cannot determine and ask for another.
2. Describe what is fixed, what varies and what you are unsure about.

## Step 2: Map

Find all candidates and sort them:

- **Fits**: follows the pattern directly.
- **Deviates**: does not quite fit. Say why, with file and line.
- **Unsure**: say what needs to be decided.

If the change is purely mechanical, suggest a script or codemod instead, so
the developer can review one rule rather than many diffs.

Stop and wait for approval.

## Step 3: Trial run

Do at most three places from **Fits**. Run the build and the affected tests.
Show the diff and stop again.

## Step 4: The rest

- Do the rest of **Fits** in batches small enough to review.
- Run the build and tests after each batch. Stop if anything fails.
- Do not touch **Deviates** or **Unsure**. The developer handles those.
- If you find a deviation along the way, skip it and add it to the list. Never
  invent your own variant.
- Do not clean up other things you notice. Mention them in the report.

## Data migrations

Never run a migration against a shared environment or production. Provide:

- a dry run that shows what would change
- checks of counts and totals before and after
- a way to roll back, or a clear warning if there is none

## Report

Number done, a list of skipped places with reasons, and what was tested.
