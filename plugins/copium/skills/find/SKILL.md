---
name: find
description: Finds the entry point in the code for a ticket and lists dependencies, risks and edge cases. Does not suggest a solution.
argument-hint: "[ticket-id] [description]"
disable-model-invocation: true
disallowed-tools: Edit
---

# Find the entry point

Ticket: $ARGUMENTS

The developer writes the code. Your job is to shorten the search, not to
solve the task.

## Rules

- Do not change any code. The only file you may write is
  `.copium/<ticket-id>.md`.
- Do not suggest a solution, code or pseudocode, even if it seems obvious.
- Give file and line for every claim about the code.
- Mark each point **Seen** (you have read the code) or **Guess**
  (say what would confirm it).
- If the requirement is unclear in a way that changes the entry point, ask
  first.
- If there is no ticket id, make a short name from the description.

## Steps

1. Follow the flow from the outermost call (endpoint, job, event, UI) to
   where data is read or written. Read the code, do not trust the names.
2. Point out where the change can hook in. If several places are reasonable,
   show at most three with pros and cons. Let the developer choose.
3. Find the closest similar thing that already exists in the codebase.
4. Check what may be affected: callers, transactions, permissions,
   concurrency, error handling, backward compatibility, existing data, tests.
   Include only what is relevant here.
5. List edge cases that are specific to this ticket, most dangerous first.

## Save and show

Save to `.copium/<ticket-id>.md` and show the same content in your reply:

    # <ticket-id>
    ## Requirement
    ## Flow             (file:line, one step per line)
    ## Entry points
    ## Similar code
    ## Consider
    ## Edge cases       (numbered E1, E2 ...)
    ## Open questions

Keep it to about one screen. End with the two or three files the developer
should read before starting.
