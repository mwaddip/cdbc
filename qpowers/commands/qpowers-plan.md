---
description: Write and review the implementation plan for a spec (.qpowers/<topic>/spec.md, once approved), in fresh subagents
---
1. Dispatch the `qpowers-planner` subagent with this task: "Write the plan for the
   spec at `.qpowers/$ARGUMENTS/spec.md`." Note the task_id it returns. If it reports
   that the spec is not ready to plan, show that to the user and stop.
2. Dispatch the `qpowers-plan-reviewer` subagent with the spec path, the plan
   directory `.qpowers/$ARGUMENTS/` and the review path
   `.qpowers/$ARGUMENTS/reviews/plan-r<N>.md` (N = 1, 2, 3).
3. If the review has Critical or Important findings, resume the planner (its task_id)
   with the review path and the findings, one line each, then review again with a new
   `qpowers-plan-reviewer` (no `task_id`). Stop when
   a review has no Critical or Important finding (Minor ones need no new round), or
   after three rounds.
4. Show the user the planner's last report and the reviewer's last verdict, with any
   findings still open, and stop. Do not start executing the plan: the user starts
   that with /qpowers-execute, in a new session.
