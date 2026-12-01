---
name: qpowers-subagent-dev
description: Use to execute a qpowers plan (.qpowers/<topic>/plan.md) task by task with qpowers-implementer and qpowers-reviewer subagents, then open a pull request. /qpowers-execute runs it, ideally in a fresh session.
---

# qpowers: subagent-driven execution

You are the controller. For each task you dispatch a fresh implementer, have a fresh
reviewer check the result, and drive a short fix loop. You never write code yourself:
your context is for coordination, and code you write skips review. When every task is
done you run the final gates and open a pull request. That PR gets the final review,
by a stronger reviewer, outside this session.

Run every task to the end without checking in with the user. Decide conflicts,
ambiguities and plan defects yourself; the spec is the authority and the plan argues
from it. Record each decision in the ledger as `Ruling: <what> because <why>; cost if
wrong: <what>`. Stop and ask the user only for an irreversible or destructive action,
a security-sensitive one, or a plan so broken that every way forward is a guess.

## Keep your context small
- Pass files by path. Never paste a brief, a report, a diff or a review into a dispatch.
- Do not read task briefs, reports or diffs yourself unless a decision needs them, and
  then only the part you need.
- One short line of narration between tool calls at most.
- Your memory does not survive compaction; the ledger and `git log` do. After a
  compaction, re-read the ledger and trust it.

## Layout
```
.qpowers/<topic>/
  spec.md  plan.md  tasks/NN-<slug>.md     from planning
  ledger.md                                 you keep it
  reports/NN.md                             implementers write
  reviews/NN-r<R>.diff  reviews/NN-r<R>.md  review packages and reviews
```

## Setup
1. Read `plan.md` (the index only).
2. If `ledger.md` exists, read it and resume: the first task without a
   `complete` or `blocked` line is next. Check `git log` agrees with the ledger.
   Otherwise create it with the first line `# qpowers ledger: <topic>`.
3. Branch: work on `q/<topic>`. If it does not exist, `git fetch origin` and
   `git switch -c q/<topic> origin/HEAD`. Never work on the default branch.
4. Baseline: on a fresh branch, run the gates the project file lists (including any
   conformance baseline) and put their summary lines in the ledger as `Baseline: ...`.

## Per task, in plan order (respect "Depends on")
1. **Start.** `BASE=$(git rev-parse --short HEAD)`. Ledger: `Task NN: start (base <BASE>)`.
2. **Implement.** Dispatch the `qpowers-implementer` subagent with:
   - the brief path, introduced as "read this first: it is your requirements";
   - the report path `.qpowers/<topic>/reports/NN.md`;
   - one line on where the task fits;
   - any ruling from the ledger that affects this task.

   Note the task_id it returns: fix rounds resume that same implementer.
3. **Handle its status.**
   - DONE: go to review.
   - DONE_WITH_CONCERNS: concerns about correctness or scope get a ruling (ledger)
     and a resume with that ruling before review. Mere observations go in the ledger.
   - NEEDS_CONTEXT: find the answer (read what is needed) and resume with it.
   - BLOCKED: give missing context and resume; or split the task into smaller briefs
     (`tasks/NNa-...`, `tasks/NNb-...`) and dispatch those; or, if the plan is wrong,
     rule on the fix and resume with the ruling. If nothing works, ledger
     `Task NN: blocked: <why>`, skip the tasks that depend on it, and continue with
     the rest. Never make the same implementer retry unchanged.
4. **Review.** Write the review package:
   `{ git --no-pager log --oneline BASE..HEAD; git --no-pager diff --stat BASE..HEAD; git --no-pager diff -U10 BASE..HEAD; } > .qpowers/<topic>/reviews/NN-r0.diff`
   (The reviewer needs the exact diff: if your shell compacts command output, run these
   uncompacted, as the shared rules say.)
   Dispatch the `qpowers-reviewer` subagent in task-review mode with the brief path,
   the report path, the diff path, the review path `.qpowers/<topic>/reviews/NN-r0.md`,
   and the plan's global constraints that bind this task.
5. **Decide.**
   - Spec ✅ and quality Approved with no findings: go to step 7.
   - Approved with Minor findings only: fix them, do not defer them (the user prefers a
     task that lands complete). One fix-loop round (step 6) with the Minors, test first
     where one applies. Defer only a Minor whose fix needs the user's decision, ledgered
     as `Task NN: minor (needs the user): <one line>`.
   - Otherwise (spec ❌, any Critical or Important, or a ⚠️ you confirm is a real gap):
     the fix loop.
6. **Fix loop, at most two rounds.** Each round:
   - Resume the implementer (its task_id) with the review file path and the open
     findings, one line each. It fixes, re-runs the covering tests, appends a fix
     report, and replies.
   - Package the fix only: `FIX_BASE` = the HEAD the last review saw, then the same
     command as step 4 with `FIX_BASE..HEAD` into `reviews/NN-r<R>.diff`.
   - Dispatch a new reviewer (no `task_id`) in re-review mode with the findings list, the brief, the
     report and the new diff, writing `reviews/NN-r<R>.md`.
   - Ledger: `Task NN: fix round R/2 (X addressed, Y open: <one-liners>)`.

   Still open after round 2: rule on each open finding and stop dispatching:
   - the reviewer is wrong, or the point is debatable: `Task NN: parked: <finding>. Ruling: <why the code stands>`;
   - real, but nothing later builds on it: park it the same way, marked real and deferred;
   - real, and later tasks build on it: rule on the smallest change that unblocks
     them, ledger it, and carry the ruling into those tasks' dispatches.
7. **Complete.** Ledger:
   `Task NN: complete (<BASE>..<HEAD>, review clean)`, or `..., <K> parked)`.

Never dispatch two subagents at once. Never move on while a Critical or Important
finding is neither fixed nor parked with a ruling.

## Finish
1. Run every gate the project file lists, including conformance against the baseline.
2. If a gate fails: dispatch one fresh implementer with the failure output's path and
   the list of failing items, then run the gates once more. Still failing: it goes in
   the PR, stated plainly.
3. Push the branch (`git push -u origin q/<topic>`) and open the PR with
   `gh pr create`; if the project file says there is no remote, skip both and write
   the body to `.qpowers/<topic>/pr.md`. The body follows the project's report format
   and adds:
   - **Rulings I made:** every ledger line containing `Ruling:`, in order;
   - **Parked and deferred:** parked findings and deferred minors;
   - **Blocked:** blocked tasks and what depends on them;
   - **Gates:** baseline and final summary lines;
   - **Open questions (not changed):** copied from plan.md;
   - any merge checklist the project file asks for.
4. Leave `.qpowers/<topic>/` in place: the PR reviewer reads it. Reply to the user
   with the PR URL and the counts (tasks complete, parked, blocked).
