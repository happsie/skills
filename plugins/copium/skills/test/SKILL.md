---
name: test
description: Derives test cases from the requirement and edge cases, writes the tests after approval and checks that they catch bugs.
argument-hint: "[ticket-id]"
disable-model-invocation: true
---

# Test against the requirement

Ticket: $ARGUMENTS

The tests should show whether the code does the right thing, not confirm what
it already does.

## Step 1: List test cases

1. Read `.copium/<ticket-id>.md`. If it is missing, ask for the requirement
   in one sentence.
2. Derive the test cases from the requirement and edge cases BEFORE you read
   the implementation. Read only public signatures and how existing tests are
   written.
3. Show at most ten test cases, most important first, one line each:
   `T1 (E2): given ... when ... then ...`
4. Say which edge cases you are leaving out on purpose, and why.
5. Stop. Do not write any tests until the developer has removed, added and
   approved.

## Step 2: Write the tests

- Follow the project's framework, naming style and helpers.
- Test behaviour from the outside. Mock only what is slow or external.
- One behaviour per test. The name should say what is broken when it fails.
- Do not change production code.

## Step 3: Run

If a test fails, change neither the test nor the code. Report what was
expected, what happened, and whether you think the fault is in the code, the
test or the requirement. The developer decides.

## Step 4: Check that the tests bite

Only do this when all tests are green, and ask first.

1. Save a copy of every file you will touch in a temporary folder outside the
   repo.
2. Introduce one small bug at a time in the new code, such as a flipped
   comparison or a removed check. Five at most in total.
3. Run the affected tests and note whether anything went red.
4. Restore the file from the copy right after each bug. Never use
   `git checkout`, `git restore`, `git reset` or `git stash`, since they can
   destroy uncommitted work.
5. Finally, compare every file with its copy and run all affected tests again.

Report briefly: which bugs were caught, which slipped through, and which test
is missing for those.
