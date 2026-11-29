---
name: qpowers-writing-plans
description: Use to turn an approved spec at .qpowers/<topic>/spec.md into an implementation plan made of small, self-contained task briefs. The qpowers-planner subagent runs it; /qpowers-plan dispatches that subagent.
---

# qpowers: writing plans

Turn an approved spec into a plan that a small-context model can carry out one task
at a time. Each task is done by a fresh implementer that sees only its own task file,
the project rules, and the files that task names. It cannot see the spec, the plan
index, other tasks or any conversation. Everything it must not guess goes in its
task file.

## Output
```
.qpowers/<topic>/
  spec.md              input, must be Status: approved
  plan.md              the index (you write it)
  tasks/01-<slug>.md   one brief per task (you write them)
  tasks/02-<slug>.md
```

## Before writing
1. Read the spec. Stop and say so, before planning anything, if its Status is not
   approved, if it has no "Call paths into the change" section, or if any call-path
   line lacks its evidence (see self-review step 5).
2. Read the code and the reference the spec names, enough to pin file paths, names
   and signatures. Search first (grep for the symbol), then read only the lines you
   need with offset and limit. Reads without a limit stop after 200 lines, and any
   result over about 12,000 characters is cut.
3. Map the files: which are created or modified, and what each is responsible for.
   Follow the project's existing layout and patterns.

## Sizing a task
A task is one behavior with its own test cycle that a fresh implementer can finish in
about ten tool calls:
- 1 to 3 files, tests included;
- one function, method or primitive, or one coherent group of tiny same-shaped ones;
- a deliverable that is tested and committed on its own.

Fold setup, configuration and docs into the task that needs them. Split wherever a
reviewer could reject one part while approving the other. When in doubt, split:
small tasks are cheap here, large ones overflow the implementer's context.

In a port, the natural task is one reference function or method plus the fixtures or
vectors that prove it.

## plan.md
```markdown
# <Topic>: plan

**Spec:** .qpowers/<topic>/spec.md
**Goal:** one sentence.
**Approach:** two or three sentences.

## Global constraints
One line each, exact values copied verbatim from the spec (versions, limits, naming,
platform rules).

## Review focus
Up to five inputs or failure modes the spec implies that no task's tests would
otherwise exercise, most likely first, each with the expected behavior. The test for
each line goes into the task that owns the code.

## Tasks
| # | Brief | Delivers | Depends on |
|---|-------|----------|------------|
| 01 | tasks/01-<slug>.md | one line | - |
| 02 | tasks/02-<slug>.md | one line | 01 |
```

## A task brief: tasks/NN-<slug>.md
```markdown
# Task NN: <name>

**Context:** one or two lines on where this fits.
**Constraints:** the global constraints that bind this task, verbatim.

**Files**
- Create: `path/to/file.ts`
- Modify: `path/to/other.ts` (which function)
- Test: `path/to/file.test.ts`

**Reference:** repository@commit `path/to/file.rs:120-168` (behavior to match)

**Interfaces**
- Uses: exact signatures from earlier tasks or existing code.
- Provides: exact names, parameter and return types that later tasks rely on.

**Steps**
- [ ] 1. Write the failing test `<test name>`:
      (the assertions as code, with exact values)
- [ ] 2. Run `<focused test command>`. Expect FAIL: <why>.
- [ ] 3. Implement `<signature>` in `<file>`.
- [ ] 4. Run `<focused test command>`. Expect PASS.
- [ ] 5. Run `<the project's full test gate>`. Expect PASS.
- [ ] 6. Commit `<explicit paths>`: "<message>".
```

## What a step contains
A step is complete when the implementer can write exactly one reasonable thing from it:
- a test step: the test name and its assertions as code, with exact values from the
  spec or the reference;
- a code step: the exact signature, its file, and any pinned values. The implementer
  writes the body. Include a body only for an algorithm the signature and the test do
  not determine, with one line on approach where a real choice remains;
- a verification step: the command and what passing looks like;
- a dependency: name the earlier task's Provides; do not repeat its code.

Never write "TBD", "handle edge cases", "add validation", "write tests for the
above", or a type no task defines. A brief longer than the code it describes has
written the code instead.

## Self-review, before you report
1. Coverage: every spec requirement maps to a task. Add the missing ones.
2. Ambiguity: every step allows exactly one reasonable thing.
3. Consistency: names and types used in later tasks match earlier Provides.
4. Review focus: each line has its test in some task.
5. Call paths: every line of the spec's "Call paths into the change" has its test in some task (a changed
   path: a test of the new behavior through that path; an unchanged path: a test, or
   a named existing test, that guards it). If the spec has no "Call paths into the change" section, stop
   and say so: the spec is not ready to plan. Likewise stop if any call-path line
   lacks its evidence (a reference `file:line` under the path the project file names,
   or a conformance vector), or cites a reference version other than the pinned one:
   list those lines and say the spec is not ready to plan.
6. Open questions: no task changes behavior on a path the spec lists under "Open
   questions (not changed)". Copy those lines into plan.md under "## Open questions
   (not changed)" so the pull request reports them.
7. Self-contained: each brief makes sense to someone who has read nothing else.
8. Order: the project file's plan conventions are followed (for example a contracts-first
   Task 1), and every test and fixture in a task works with only the tasks before it done.
   A test whose input needs a later task's code (for example parsing a whole
   transaction before transaction parsing is threaded) cannot go red for the right
   reason, and its implementer will improvise around it: move the test to the later
   task, or give it inputs that need nothing later.

Fix what you find in place.

## Report
Reply in at most ten lines: the plan path, the number of tasks with their one-line
deliverables, and every question the spec left open that you had to decide, each as
"Decided: <what> because <why>". Do not paste the plan. End with: "For the user:
review .qpowers/<topic>/plan.md and its task briefs; when you are satisfied, start a
new session and run /qpowers-execute <topic>. Nobody else starts it."
