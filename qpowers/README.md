# qpowers

A condensed port of the cdbc / superpowers workflow (brainstorm → spec → plan →
subagent execution, test-driven) for [OpenCode](https://opencode.ai) and **small-context
local models**. It was built and tuned on Qwen3.6-35B-A3B served by llama.cpp, working
on a consensus-critical codebase with no frontier model to review its output, so its
guardrails come from observed failures rather than theory.

## What is different from the Claude Code skills
- **Small context, by design.** Skills are short. A plugin caps every read and search
  result (`plugins/context-guard.ts`: reads default to 200 lines, results cut at 12k
  characters with a hint), and the brainstorming session sends its code questions to
  the `explore` subagent so only answers enter its window.
- **Evidence or open question.** Every behavior claim in a spec cites the reference
  (`file:line`) or a conformance vector. Whatever the evidence does not settle goes
  under "Open questions (not changed)" and stays as it is: an unchanged open question
  is safe, a guessed change is a possible divergence.
- **Review loops in fresh contexts.** A spec reviewer and an adversary review every
  spec (at most three rounds), a plan reviewer every plan, a task reviewer every
  task. Reviews open with verbatim quotes that the controller greps (proof of
  reading). The controller ranks findings itself by one question ("if I ignored it,
  would the built code or its tests differ?"), so a reviewer's mislabelled Minor or
  Critical does not steer the loop; a wrong or missing citation behind any claim is
  Critical by definition.
- **Phases start only on the user's word.** A subagent finishing never starts the
  next phase.
- **Plans are checked for order:** every test in a task must work with only the
  earlier tasks done, so no implementer is left improvising around missing code.
- **Bytes are never read by eye.** Models miscount hex and VLQ. Byte strings come from
  vectors or fixtures, or go through the project's oracle; offsets come from the
  project's own parser.

## Install
The skills install with the [skills CLI](https://github.com/vercel-labs/skills):
```bash
npx skills add https://github.com/mwaddip/cdbc/tree/master/qpowers -a opencode -g
```
The agents, commands, plugin and shared rules are OpenCode files the skills CLI does
not install; `install.sh` copies them (and the skills too, unless `--no-skills`):
```bash
git clone https://github.com/mwaddip/cdbc.git
bash cdbc/qpowers/install.sh                # into $OPENCODE_CONFIG_DIR or ~/.config/opencode
bash cdbc/qpowers/install.sh --no-skills    # when the skills came from npx skills
```
Then:
1. Start from `opencode.example.jsonc`: the local provider, a per-response output
   limit, the shared rules in `instructions`, and git/gh/npm guardrails.
2. Write a `RULES.local.md` next to it for your setup: how to get exact shell output
   if your shell compacts it (RTK: `rtk proxy <command>`), and the model name for the
   commit trailer (`Agent: <model> (local)`).
3. In each project, an `AGENTS.md` says what the project is, its gates and its
   pitfalls; an untracked `AGENTS.local.md` holds your machine's paths, tools and
   private notes. The agents read both, and look for a "Where things are" section
   (reference sources, conformance data, oracle) when they brief reviewers.

## Use
- `/qpowers-brainstorm`: work out a change with the user; ends with an approved spec
  in `.qpowers/<topic>/spec.md` after the review loop.
- `/qpowers-plan <topic>`: the planner writes `plan.md` and self-contained task briefs;
  the plan reviewer checks coverage, order, briefs and literal bytes.
- `/qpowers-execute <topic>`: one implementer and one reviewer per task, a fix loop
  (Minor findings included), the gates, and a pull request with a merge checklist.

Keep `.qpowers/` out of git (`.git/info/exclude`). OpenCode's search tools use
ripgrep, which then skips it too; a `.ignore` file at the repository root containing
`!/.qpowers/` (itself excluded from git) makes it searchable again.

## Lessons from running it
- Turn on reasoning display (`/thinking` in OpenCode) and watch for loops; `Esc` stops a
  response. A per-response output limit bounds the damage.
- Do not use repetition penalties (llama.cpp's DRY and similar) for agents: an agent
  must repeat file paths and existing code verbatim, and the penalty corrupted both.
- A model that is stuck usually lacks a tool, not a rule: give it the command that
  answers the question (a parser printing positions, an oracle, a call graph) rather
  than another prohibition.

## Credits
The skills are condensed rewrites of [superpowers](https://github.com/obra/superpowers)
by Jesse Vincent (MIT): brainstorming, writing-plans, subagent-driven-development and
test-driven-development. See `../NOTICE`.
