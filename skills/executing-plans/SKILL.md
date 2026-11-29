---
name: executing-plans
description: Use when you have a written implementation plan to execute in a separate session with review checkpoints
---

<!--
Derived from superpowers:executing-plans (MIT, Copyright (c) 2025 Jesse Vincent).
Upstream: https://github.com/obra/superpowers
Modifications by mwaddip: cross-skill references updated to cdbc: namespace;
note about subagents reframed for the cdbc:dispatching-plans multi-window model;
Integration section updated to drop git-worktrees dependency.
Synced with superpowers 7.0.2 (selectively): "Rulings, not stalls" and
the continuous-execution rule from upstream's inline executor are
imported and fitted to the cdbc model (executors in visible kitty
windows; the operator IS the failure-detection layer, so stopping only
happens on the four cases); the Common Rationalizations table is
adapted to cdbc, dropping rows that reference upstream's ledger file,
per-task reviewers, or final-review flow that cdbc handles out of
band via cdbc:requesting-code-review. Upstream's workspace/ledger
helper scripts (sdd-workspace, task-start, task-done) and SDD
machinery are deliberately NOT imported.
-->

# Executing Plans

## Overview

Load plan, review critically, execute all tasks, report when complete.

**Announce at start:** "I'm using the executing-plans skill to implement this plan."

**Note:** For multi-module work where you want autonomous parallel execution across kitty windows, use `cdbc:dispatching-plans` instead — that skill produces and dispatches per-module plans, then runs this skill on the executor side of each dispatch. Use this skill directly only when you have a single plan to execute in the current session.

## Continuous Execution

Do not pause to check in with your human partner between tasks. In the
cdbc model you are already running in a visible kitty window — the
operator is watching your output in real time and can interrupt the
moment they see drift. Progress prompts spend their attention; the
window itself is the checkpoint. Execute every task from the plan
without stopping, except for the four cases in "When to Stop and Ask
for Help" below.

## Rulings, Not Stalls

Conflicts, ambiguities, plan defects — decide them. The spec (and the
project's shared contracts from `cdbc:design-by-contract-for-ai-agents`)
is the binding authority; the plan is its argument; your judgment
settles what neither answers. Record each decision in your session
output as `Ruling: <what you decided> — <why> — <what it costs if
wrong>` so the operator can see and challenge it as it happens, and
keep going. Deviating from the plan without a visible ruling is a
decision made in secret.

A plan is wrong — a step contradicts the spec, an interface from an
earlier task doesn't match what this task consumes, a command that
cannot work — is the usual case for a ruling. Rule on the smallest
change that satisfies the spec, log the ruling, and continue.

## The Process

### Step 1: Load and Review Plan
1. Read plan file
2. Review critically - identify any questions or concerns about the plan
3. If concerns: Raise them with your human partner before starting
4. If no concerns: Create TodoWrite and proceed

### Step 2: Execute Tasks

For each task:
1. Mark as in_progress
2. Follow each step exactly (plan has bite-sized steps)
3. Run verifications as specified
4. Mark as completed

### Step 3: Complete Development

After all tasks complete and verified:
- Announce: "I'm using the finishing-a-development-branch skill to complete this work."
- **REQUIRED SUB-SKILL:** Use cdbc:finishing-a-development-branch
- Follow that skill to verify tests, present options, execute choice

## When to Stop and Ask for Help

Four things stop you, and only these:

- an irreversible or destructive operation (force-push, rewriting shared
  history, dropping a production table);
- a security-sensitive action (handling a secret, changing auth, broad
  permissions grants);
- a side effect outside this worktree that norms say you ask about
  first — a merge, a push to a shared branch, a publish;
- a plan so broken that every path forward is a guess (not a conflict
  you could rule on — a plan with no reachable spec and gaps at every
  turn).

Everything else — missing dependencies, failing tests, unclear
instructions, repeated verification failures — is a ruling or a
debugging task, not a stall. Rule and continue, or debug the failure
in the usual way (reproduce, isolate, fix). Ask for clarification
only when the plan is genuinely too broken to rule on; the operator
watching this window will interrupt earlier if they see drift.

## When to Revisit Earlier Steps

**Return to Review (Step 1) when:**
- Partner updates the plan based on your feedback
- Fundamental approach needs rethinking (rare — most mismatches
  are rulings; see "Rulings, Not Stalls")

## Remember
- Review plan critically first
- Follow plan steps exactly
- Don't skip verifications
- Reference skills when plan says to
- Stop when blocked, don't guess
- Never start implementation on main/master branch without explicit user consent

## Common Rationalizations

| Excuse | Reality |
|--------|---------|
| "I remember what Task N says" | You remember a summary. Read the task: it has the exact values, signatures, and tests. |
| "The plan's code is right, skip watching the test fail" | A test you never saw fail proves nothing. Watching it fail is a step, not a formality — run it. |
| "I'll run the full suite at the end instead of per step" | Per-step runs are how you learn which step broke it. The end-of-task run is the contract, not a substitute. |
| "The plan is wrong here, I'll just do the right thing" | Do the right thing AND log the ruling in your session output. Unlogged deviation is a decision made in secret — the operator can't challenge what they can't see. |
| "Let me check in before the next task" | The operator chose continuous execution so they could watch, not so they'd be asked. The four stops in "When to Stop and Ask for Help" stop you; nothing else does. |
| "Tests should pass, the change was trivial" | "Should" is not evidence. The step says `Expected:`; compare its output against real output. |
| "The fix is obvious, no need for a failing test first" | The failing test is the only proof the bug was real and is now gone. Without it you have a diff and a hope. |
| "I read my own diff carefully; a code review is redundant" | Same author, same blind spots. When the plan reports back, the main session runs `cdbc:requesting-code-review` — that is the one fresh context this run buys. |

## Integration

**Required workflow skills:**
- **cdbc:writing-multi-module-plans** - Creates the plan this skill executes
- **cdbc:finishing-a-development-branch** - Complete development after all tasks

**Optional:**
- Use git worktrees for isolated workspaces where your harness supports them
