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
- Mark a point **Guess** when you have not read the code that proves it, and
  say what would confirm it. Everything unmarked is something you have read.
- If the requirement is unclear in a way that changes the entry point, ask
  first.
- If there is no ticket id, make a short name from the description.

## Steps

1. Follow the flow from the outermost call (endpoint, job, event, UI) to
   where data is read or written. Read the code, do not trust the names.
2. Point out where the change can hook in. If several places are reasonable,
   show at most three, one line each with the main trade-off. Let the
   developer choose.
3. Find the closest similar thing that already exists in the codebase.
4. Check what may be affected: callers, transactions, permissions,
   concurrency, error handling, backward compatibility, existing data, tests.
   Keep only what would break or change how the code is written.
5. Find the edge cases that are specific to this ticket. Keep the ones that
   would bite, most dangerous first, five at most.

## Save and show

Save to `.copium/<ticket-id>.md` and show the same content in your reply,
with nothing before or after it:

    # <ticket-id>
    <The requirement in one sentence.>

    **Start here:** <file:line, and why in a few words>

    ## Flow             (file:line and a few words, only the steps that matter)
    ## Options          (only if there is a real choice of where to hook in)
    ## Watch out        (numbered E1, E2 ... only what would bite)
    ## Ask              (only questions that block the work, two at most)

Be blunt. The developer will read the code, so point at it, do not explain it.

- Aim for 15 lines. 25 is the hard limit, blank lines not counted, and only
  for a ticket that needs it. Count them before you save.
- One line per point, under 100 characters. No tables, no nested lists.
- Leave out a section that has nothing to say.
- Similar code gets one line under **Start here**, if it is worth copying.
- Leave out what you checked and found fine, and how you found things out.
- If it does not fit, cut the least important points. Do not pack more into
  each line. If you cut an edge case, end with how many you left out.
