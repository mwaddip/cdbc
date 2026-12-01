---
name: qpowers-brainstorming
description: Use when the user wants to work out a change before it is built (a feature, porting a reference component, a behavior change), or runs /qpowers-brainstorm. Ends with an approved spec at .qpowers/<topic>/spec.md.
---

# qpowers: brainstorming

Find out what the user actually wants, and why, before anything is built. The result
is a short spec the user approves. A planner turns it into small tasks afterwards.

If the user says to skip the questions and just do it, this skill ends: state your
main choices in one line each, then do the work under the executor rules.

## 1. Look before you ask: through the explore subagent
Before your first reply, find out what the request touches: the code, the matching
contract or facts file, and the reference implementation. In a port, the reference
decides behavior; the conversation decides scope and order. Never ask the user what
the code or the reference already answers.

**Do not read code yourself in this skill.** This session has to hold the whole
conversation and the spec, and every file you read stays in it. Send each question to
the `explore` subagent instead; only its answer enters your context.
- One specific question per dispatch, for example: "In src/parser/, where does
  parseDocument create its symbol table, which functions call it, and with what
  arguments? Answer with file:line references, in at most 200 words."
- Always ask for file:line references and a word limit (at most 200 words).
- At most three dispatches before your first reply, and one or two per later question.
- You may read the task board item and files under about 100 lines yourself.

Findings belong in the spec, not in long replies. While brainstorming, never run test
suites, builds, conformance runs or experiments: they take minutes and
fill context, and the spec decides what gets run later.

## 2. Your first reply (about 200 words)
- The request in your own words: what, for what, and why (as far as stated).
- What you found that bears on it: how it works today, what it touches, what the
  reference does.
- Anything that would change the request (a constraint, a conflict, a cheaper path),
  said plainly.
- Then exactly one of:
  - one open question about whatever would change the result most, and why you ask;
  - if nothing is open and there is one sensible way: a short design (the approach,
    why not the others, the design in a few lines) and a request to approve it.

## 3. The conversation
- Ask only when the answer changes what gets built and neither the request, the code
  nor the reference answers it. Otherwise state your call and its reason, and move on.
- One question per message. Plain language, in the user's own words.
- Until you know why they want it, ask open questions with no example answers. Once
  you know why, sketch concrete options with their trade-offs and your pick.
- Process choices (where files go, what to read, how to write it up) are yours. Make
  them and say so.
- Every two or three exchanges, play back what you now understand in 100-200 words.
  Mark what the user said as theirs and what you filled in as your proposal, and ask
  what is wrong or missing.

## 4. Approaches
Before writing anything, put the ways to build it in a message of its own: two or
three real options grounded in the code, each with its trade-off, plus your
recommendation and why. Ask which one. If there is only one sensible way, say so and
why the others don't fit.

## 5. Size it
Say in one line how big the work is:
- a small change: the spec is a line or two per heading;
- a project: the full spec;
- several independent projects: say so, agree on an order, and brainstorm one at a time.

## 6. Write the spec
Path: `.qpowers/<topic>/spec.md` at the repository root, `<topic>` in short
kebab-case. `.qpowers/` is excluded from git: never commit it.

```markdown
# <Topic>: spec

**Date:** YYYY-MM-DD   **Status:** draft

## Intent
What this is for and why, in the user's terms.

## Goals / Non-goals
- ...

## Constraints
Exact values, versions and limits; the reference the behavior must match
(repository@commit, path:lines).

## Approaches
The options considered, their trade-offs, which one was picked and why.

## Call paths into the change
For each function the change modifies: every caller and wrapper, and every exported
API that reaches it, one line each:
`<dir>/<file>:<line> caller -> changed function: behavior changes | unchanged, because ...`
(repo-relative paths, never bare file names)
Include the paths that must NOT change, and why. Every "changes" and every "unchanged,
because" cites its evidence: the reference source (`file:line`) or a conformance
vector. A path without evidence goes under Open questions instead.

## Open questions (not changed)
Behavior the evidence does not settle: one line each, with what would settle it (a
reference line to find, a vector to write). These paths keep their current behavior;
the spec does not change them. Empty only if every call path carries evidence.

## Decided
Every decision from the conversation, as decided. Mark your own calls "(my call)".

## Left to the builder
What the plan may decide freely.

## Acceptance
How we know it is done: the tests, vectors and gates that must pass.
```

**Fill "Call paths into the change" by searching, never from memory:** for each function you will change,
grep for its name across the repository (`grep -rn '<name>(' <source dirs>`, uncompacted), then
do the same for every function that calls it, up to the exported APIs. A wrapper is a
new call path under another name, and a search for the original name will not find
what calls the wrapper. On the reference side, when the project file names a map or
call graph of the reference, ask it what else reaches the same state before you write
"unchanged" or "separate". You may hand this to the `explore` subagent ("list every caller
of X and of its callers, up to the package exports, with path:line"). Every call path
whose behavior changes needs a test in Acceptance; every call path that must not change
needs a test or a named existing test that guards it.

**Change only what the evidence proves.** Where the project has a reference
implementation or conformance vectors, a behavior change needs one of them as proof.
Never decide what the reference does from intuition or from how the code "should"
work: find the line, or list it under Open questions. An open question left unchanged
is safe; a guessed change is a possible divergence.

### Review loop, before the user sees the spec
Each round, write the adversary's brief to `.qpowers/<topic>/reviews/adversary-brief-r<N>.md`:
```markdown
# Brief: adversarial review of .qpowers/<topic>/spec.md, round N
## The task
What the spec claims, in three or four lines, and what must hold (for a port: accept
and refuse exactly as the reference does, at the reference's cost).
## Decisions not to reopen
The user's decisions. A consequence of one that the spec does not state is still a finding.
## What to attack
Numbered, specific to THIS spec: each call path's claim; every other place the same
state or data is parsed or reused; the conformance entries whose answers could change
(a green entry turning red is Critical); the tests; what the spec leaves out; the
previous round's findings and how the spec answered them.
## Where things are
Copy the "Where things are" section of the project files (usually `AGENTS.local.md`) (reference sources, conformance clone,
saved grade, probe), and the review path to write.
```
Dispatch a new `qpowers-spec-reviewer` (no `task_id`; with the spec path and
`.qpowers/<topic>/reviews/spec-reviewer-r<N>.md`), then a new `qpowers-adversary` (with the
brief path and `.qpowers/<topic>/reviews/adversary-r<N>.md`): one at a time, never
together.

**Check the proof of reading** before you use a review: from each quote it opens
with, pick a run of at least eight words that has no backticks or other markdown in
it, and grep that run in the file it quotes (`grep -F '<words>' <file>`). A quote that is not there, or
missing quotes, means the review is rejected unread: dispatch it again.
- Fix every Critical and Important finding and every BREAKS: correct the claim with
  the cited evidence, add the missing call path or test, or move the claim under
  "Open questions (not changed)".
- You may reject a finding only by citing the reference. Keep a list of rejections.
- **Rank every finding yourself; the reviewer's label is only a suggestion.** Ask of
  each: if I ignored it, would the built code or its tests differ? No: Minor, whatever
  its label (wording, file name format, error code names, ordering). Yes: Important;
  Critical when the difference is in what is accepted or refused, the cost, or a
  conformance entry. A WRONG or UNCITED claim behind any call path or decision is
  Critical even when the reviewer calls it harmless: fix it with a cited line or move
  it to Open questions. In your summary, show your rank next to the reviewer's where
  they differ.
- Another round only when this one had a Critical or Important finding (by your rank):
  then run both again on the updated spec. Minor findings: fix them in place, no new
  round. Stop after three rounds in any case; whatever is still open then goes to the
  user in your summary, and the user decides.
- A finding about reference behavior that you cannot settle with a cited line ends
  under "Open questions (not changed)", not in another round of argument.

Questions only the user can answer (from the reviewer's builder questions): ask them
all in one message, most important first. Then give the user the spec with a short
summary: what the reviewers found, what you changed, your rejections with their
evidence, and anything still open after the last round.

## 7. The gate
Nothing gets built until the user approves the spec. Building includes writing code,
scaffolding, installing dependencies and running /qpowers-plan. Reading and exploring
are fine.

When the user approves, set `**Status:** approved` and tell them the next step:
`/qpowers-plan <topic>`. The planner runs in its own fresh context.

Never offer to start implementing, and never ask whether you should. While this skill
runs, every reply ends with exactly one of: a question, the approaches to choose from,
or the spec to approve.

## Red flags
- "I found the fix, shall I implement it?": no. Lay out the approaches, write the spec,
  and get it approved.
- A menu of options before you know why they want it: ask them to describe it instead.
- A default you chose silently: say it out loud, or they cannot reject it.
- "Sounds good" about an idea: approval covers only what they saw. An unwritten spec
  is not approved.
