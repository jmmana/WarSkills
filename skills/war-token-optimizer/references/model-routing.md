# Model routing

How to choose a tier for a step. The table itself lives in [SKILL.md](../SKILL.md); this page covers the judgment around it.

## Signals per tier

**Haiku fits when** the answer is found, not invented: locating code, counting, listing, reading a log, running a test command and reporting failures, renaming, moving, formatting, bumping a version. Success is easy to check.

**Sonnet fits when** the work needs code to be written or changed with local reasoning: a feature, a bug fix with a known symptom, a refactor, tests, docs. It is the default. When unsure between Haiku and Sonnet, pick Sonnet; when unsure between Sonnet and Opus, pick Sonnet and escalate on evidence.

**Opus fits when** the cost of a wrong decision is higher than the cost of the model: a plan that many later steps depend on, a final review before a change to core code or a public API, a hard trade-off with no clear answer, or a step Sonnet failed twice.

**Fable** is never chosen on your own. Ask the user, state why, and wait for a yes.

## Escalate on evidence, then step down

Escalate for a concrete reason: a failed attempt, a contradiction between sources, real ambiguity in the requirements. "It feels big" is not evidence. After the Opus step ends (plan written, review done), return to Sonnet. A typical chain:

1. Opus: one bounded planning pass that writes a plan file.
2. Sonnet: implement the plan step by step.
3. Haiku: run affected checks, summarize failures.
4. Opus: one final review if the change touches core code or a public API.

## Splitting mixed work

Break a request into steps and assign a tier per step instead of running everything at the highest tier it contains. "Find the cause of the flaky test and fix it" is a Haiku search, a Sonnet fix, a Haiku re-run.

## Main session model

Run the main session on Sonnet for routine work (`/model sonnet`). The alias `opusplan` uses Opus in plan mode and Sonnet for execution, which matches the chain above.

## The classifier

`scripts/classify-task.sh` applies a case-insensitive keyword heuristic: Opus phrases first, then Haiku signals, else Sonnet. It is a starting point for your own judgment and never returns Fable.
