---
name: writing-multi-module-plans
description: "Use when you have a brainstormed design with module boundary annotations - produces N per-module implementation plans plus an execution DAG for cdbc:dispatching-plans. For single-module work, use upstream writing-plans (or superpowers:writing-plans) instead."
---

<!--
Derived from superpowers:writing-plans (MIT, Copyright (c) 2025 Jesse Vincent).
Upstream: https://github.com/obra/superpowers
Modifications by mwaddip:
- Renamed (this skill produces N plans + a DAG, not one plan)
- New "Input: Module Pointers in the Design Doc" section
- New DAG file output for cdbc:dispatching-plans consumption
- Per-plan Preserve Context flag
- Plan header gains Module / Working Directory / Depends On fields
- Execution Handoff points at cdbc:dispatching-plans + cdbc:executing-plans
- Cross-skill references updated to cdbc: namespace
- Synced with superpowers 7.0.2: Spec pointer, Global Constraints block,
  Review Focus section, per-task Interfaces blocks (consumes/produces),
  "What a Step Contains" guidance, and Self-Review with the proportion
  check (6.4.2/7.0.1-era improvements), all fitted to the multi-module
  per-plan structure
-->

# Writing Multi-Module Plans

## Overview

Given a design doc with module boundary annotations (from `cdbc:brainstorming` or hand-marked), produce N per-module implementation plans plus an execution DAG. Each plan is written for an engineer who has not seen this codebase or this design doc: assume they write idiomatic code in the project's language once they know the exact interface and the exact test, and that they will make a reasonable choice wherever the plan leaves one open. What they cannot know is what you decided: which files, which names and signatures, which values from the spec, which tests prove each task. Document those. DRY. YAGNI. TDD. Frequent commits.

The DAG tells `cdbc:dispatching-plans` the execution order and per-plan context-preservation flags.

**Announce at start:** "I'm using the writing-multi-module-plans skill to produce per-module plans."

**Context:** Run this in the main session of a cdbc-managed multi-component project. Contracts should already exist (via `cdbc:design-by-contract-for-ai-agents` bootstrap).

**Save plans to:** `docs/plans/<YYYY-MM-DD>-<feature-name>/`
- `<feature-name>-<module>.md` for each plan
- `<feature-name>.dag.md` for the execution DAG

## Input: Module Pointers in the Design Doc

The design doc (from `cdbc:brainstorming` or hand-marked) is expected to end with a Module Decomposition section:

```markdown
## Module Decomposition

| Order | Module | Path | Depends On | Preserve Context |
|-------|--------|------|------------|------------------|
| 1 | core-auth | `crates/auth` | — | — |
| 2 | api-handlers | `crates/api` | core-auth | — |
| 3 | core-auth-cleanup | `crates/auth` | api-handlers | yes |
```

Column meanings:

- **Order**: execution sequence number. Rows with the same Order may run in parallel.
- **Module**: a short name for the dispatched work. Used as the window identifier. Same module name across rows = same logical window (when Preserve Context is set).
- **Path**: working directory the executor session will `cd` into (relative to repo root).
- **Depends On**: prior modules whose completion is a prerequisite. Comma-separated module names. The dispatcher waits for each named upstream module to ack completion before sending this plan.
- **Preserve Context**: `yes` = dispatch into the existing window for this module without `/clear` (executor keeps prior session context). Blank or `no` = `/clear` first or open a fresh window. Only meaningful when a module name repeats in a later row.

**If the design doc has no Module Decomposition section**, this is the wrong skill — fall back to upstream `superpowers:writing-plans` for a single-plan flow.

## Output

For a design doc named `feature-auth.md`, produce a plans directory:

```
docs/plans/2026-05-26-feature-auth/
├── feature-auth.dag.md
├── feature-auth-core-auth.md
├── feature-auth-api-handlers.md
└── feature-auth-core-auth-cleanup.md
```

## DAG File Format

```markdown
# feature-auth — Execution DAG

| Order | Module | Plan File | Path | Depends On | Preserve Context |
|-------|--------|-----------|------|------------|------------------|
| 1 | core-auth | feature-auth-core-auth.md | crates/auth | — | — |
| 2 | api-handlers | feature-auth-api-handlers.md | crates/api | core-auth | — |
| 3 | core-auth-cleanup | feature-auth-core-auth-cleanup.md | crates/auth | api-handlers | yes |
```

`cdbc:dispatching-plans` reads this file to drive per-window dispatch. The dispatcher resolves plan file paths relative to the DAG file's directory.

## Per-Plan File Structure

Before defining tasks inside a plan, map out which files that module will create or modify and what each one is responsible for. This is where decomposition decisions get locked in.

- Design units with clear boundaries and well-defined interfaces. Each file should have one clear responsibility.
- You reason best about code you can hold in context at once, and your edits are more reliable when files are focused. Prefer smaller, focused files over large ones that do too much.
- Files that change together should live together. Split by responsibility, not by technical layer.
- In existing codebases, follow established patterns.

Cross-module dependencies travel through the contracts set up by `cdbc:design-by-contract-for-ai-agents`: no plan edits another module's internals, and no plan rewrites a shared contract without a prior dedicated contract-update plan.

## Task Right-Sizing

A task is the smallest unit that carries its own test cycle and is worth a fresh reviewer's gate. When drawing task boundaries: fold setup, configuration, scaffolding, and documentation steps into the task whose deliverable needs them; split only where a reviewer could meaningfully reject one task while approving its neighbor. Each task ends with an independently testable deliverable.

## Step Granularity

**Each step is one action with a checkable result:**
- "Write the failing test" - step
- "Run it to make sure it fails" - step
- "Implement the minimal code to make the test pass" - step
- "Run the tests and make sure they pass" - step
- "Commit" - step

## Plan Document Header

Each per-module plan file starts with this header. **Module**, **Working Directory**, and **Depends On** are the cdbc additions on top of the upstream shape; **Spec**, **Global Constraints**, and **Review Focus** are the fields `writing-plans` v7.0.2 pulls from the spec.

```markdown
# [Feature Name] — [Module Name] Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use cdbc:executing-plans to implement this plan task-by-task.

**Module:** [module-name]
**Working Directory:** [path relative to repo root]
**Goal:** [One sentence describing what this module builds in this phase]
**Architecture:** [2-3 sentences about approach, scoped to this module]
**Tech Stack:** [Key technologies/libraries used by this module]
**Depends On:** [Prior modules whose completion is prerequisite; their outputs are committed and readable by this executor]

**Spec:** [path to the design doc / spec this plan argues from — the plan
travels with its spec, and conflicts inside the plan resolve against it]

## Global Constraints

[The spec's project-wide requirements that apply to this module — version
floors, dependency limits, naming and copy rules, platform requirements,
and the module's slice of any shared contracts (`facts/`, interface
headers) it must honor — one line each, with exact values copied verbatim.
Every task's requirements implicitly include this section. One Global
Constraints block per plan; identical text may appear in sibling plans
when the constraint is cross-module.]

## Review Focus

[Up to five inputs or failure modes the spec implies but no task's tests
exercise that are most likely to bite a person using this module — one
line each, most likely first, naming the input or condition and the
behavior a reasonable person would expect. The spec is a vision document:
its silence on an input is not permission for that input to break the
program. Write the list here, once, with the spec in front of you. Then,
for each line, add the test that pins it to the task that owns the code,
in that task's own step style. An empty section means you checked and
found none, not that you skipped the check.]

---
```

## Task Structure

Each task carries an **Interfaces** block — upstream v7.0.2's way of handing a task's implementer the exact names and types the task consumes from earlier tasks and produces for later ones, without them having to re-read the whole plan. In a multi-module plan, this block also names any shared contracts the task touches.

````markdown
### Task N: [Component Name]

**Files:**
- Create: `exact/path/to/file.py`
- Modify: `exact/path/to/existing.py:123-145`
- Test: `tests/exact/path/to/test.py`

**Interfaces:**
- Consumes: [what this task uses from earlier tasks IN THIS PLAN — exact
  signatures — and from upstream modules named in Depends On, by their
  committed, documented contract]
- Produces: [what later tasks in this plan (and any downstream modules
  that depend on this one) rely on — exact function names, parameter and
  return types. A task's implementer sees only their own task's text;
  this block is how they learn what neighbors use.]

- [ ] **Step 1: Write the failing test**

```python
def test_specific_behavior():
    result = function(input)
    assert result == expected
```

- [ ] **Step 2: Run test to verify it fails**

Run: `pytest tests/path/test.py::test_name -v`
Expected: FAIL with "function not defined"

- [ ] **Step 3: Implement `function(input: InputType) -> ResultType` in `exact/path/to/file.py`**

One line on the approach when the signature and the test leave a choice
(which library call, which data structure); a code block only for an
algorithm they do not determine.

- [ ] **Step 4: Run test to verify it passes**

Run: `pytest tests/path/test.py::test_name -v`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add tests/path/test.py src/path/file.py
git commit -m "feat: add specific feature"
```
````

## What a Step Contains

A step is done when the implementer can write exactly one reasonable thing
from it. That is the whole requirement: unambiguous, not complete. Each
kind of step carries what makes it unambiguous and nothing more:

- **A test step:** the test's name and its assertions, as code, with the
  spec's exact values in them.
- **A code step:** the exact signature (name, parameters, return type), the
  file it lives in, and the specific values the spec pins. The implementer
  writes the body. A body appears only for an algorithm the signature and
  tests do not determine, or for exact copy the spec fixes.
- **A verification step:** the command to run and the output that means it
  passed.
- **A reference to another task:** that task's Interfaces block (in this
  plan) or the upstream module's committed contract (across plans) says
  what to use; the plan does not repeat that code.

A plan is the set of decisions the implementer cannot make alone. A plan
longer than the code it describes has written the code instead. Lines that
decide nothing ("TBD", "handle edge cases", "add appropriate validation",
"write tests for the above", a type or function no task defines) are the
opposite failure, and the self-review catches both.

## Splitting a Module Across Multiple Plans

A module appears in multiple rows when its work has interleaved dependencies — e.g., module A's first phase produces an interface module B consumes, and module A's follow-up depends on B existing. The brainstorm step should have surfaced this and emitted multiple rows with the same Module name.

Each row gets its own plan file with a suffix:
- `feature-auth-core-auth.md` (Order 1)
- `feature-auth-core-auth-cleanup.md` (Order 3, depends on api-handlers, preserve_context=yes)

The Preserve Context flag determines whether the executor session running plan 1 stays alive (kept window, no /clear) for plan 3, or gets a fresh context. Same-context preserves discussion history (useful for "remember what we settled on for X?"); fresh context avoids drift but loses memory.

## Self-Review

After writing every plan AND the DAG, look at the design doc with fresh eyes and run this checklist yourself — not a subagent dispatch. Spec coverage is checked plan-by-plan; proportion, type consistency, and Review Focus are checked per plan, with one final cross-plan pass for interfaces.

**1. Spec coverage (per plan, then once across all plans):** Skim each section/requirement in the design doc. Can you point to a task — in some plan — that implements it? List any gaps.

**2. Step scan (per plan):** Every step must let the implementer write exactly one reasonable thing, and no step may carry more than that: a line that decides nothing is a gap, a function body the signature and tests already determine is a transcript. Fix both.

**3. Type consistency (per plan and cross-plan):** Within a plan, do the types, method signatures, and property names you used in later tasks match what you defined in earlier tasks? Across plans, does what an upstream module's final tasks **Produces** match what downstream plans' **Depends On** / Interfaces blocks **Consumes**? A function called `clearLayers()` in one plan but `clearFullLayers()` in another is a bug the dispatcher won't catch — fix it now.

**4. Review Focus (per plan):** For each input class or failure mode the spec implies, is there a task whose tests exercise it? The five uncovered ones most likely to bite a person using the module go in that plan's Review Focus section, and each line there gets its test added to the owning task.

**5. Proportion (per plan):** Compare the plan's length to the slice of the spec it implements. A plan several times longer than its spec slice is a transcript of the program, not a plan. If code blocks are most of the document, replace bodies with signatures, test names and assertions, and check that each step is still unambiguous.

**6. DAG sanity:** Does every `Depends On` edge resolve to a plan in the set? Does every row's Preserve Context flag make sense given whether that module appears later?

If you find issues, fix them inline. No need to re-review — just fix and move on.

## Remember

- Exact file paths always (relative to the module's working directory)
- Decisions only — not code the signature and tests already determine
- Exact commands with expected output
- Reference cdbc skills with explicit `cdbc:` prefix
- DRY, YAGNI, TDD, frequent commits
- For modules with "Depends On" — assume those upstream modules' work is already committed and available to read (the dispatcher waits for upstream completion before sending this plan)
- Each plan must be standalone: an executor with only this plan + the project's contracts + their working directory must be able to complete the work without consulting the main session

## Execution Handoff

After saving the plans + DAG and running the Self-Review, offer execution choice:

**"Plans complete. Saved to `docs/plans/<dirname>/`. Two execution options:**

**1. Auto-dispatched (recommended for multi-module)** — `cdbc:dispatching-plans` opens N kitty windows in DAG order, dispatches each plan, watches for completion, reports back for main-session review.

**2. Parallel Session (manual)** — Open a new kitty session per plan yourself, each running `cdbc:executing-plans` on its plan file. You handle DAG ordering and ack tracking.

**Which approach?"**

**If Auto-dispatched chosen:**
- **REQUIRED SUB-SKILL:** Use `cdbc:dispatching-plans`
- It reads the DAG file and orchestrates window opens, prompt dispatch, and completion tracking

**If Parallel Session chosen:**
- Guide your human partner to open new sessions per plan in DAG order
- Each new session uses `cdbc:executing-plans` on its assigned plan file
- The main session does code review when each plan reports back

## When to Use

This skill applies when the brainstormed design has a Module Decomposition section indicating multi-module work. For a single-feature plan with no module split, use upstream `superpowers:writing-plans` instead.

## Limitations

- Use only when the task clearly involves multi-module work with module pointers in the design doc.
- Do not produce a DAG more complex than the design supports — if module dependencies are unclear, surface that to the operator and let them clarify before splitting.
- Stop and ask for clarification if the design doc's Module Decomposition section is missing required columns or has ambiguous dependencies.
