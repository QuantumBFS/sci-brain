---
name: how-to-flow
description: Agentic trigger. Use when one hard, testable goal resists a direct solution and needs an autonomous decide–simulate–learn–backjump search.
---

## Installed resources

Keep the working directory at the user's project. Resolve this loaded `SKILL.md`
with `Path(path).resolve()` before locating resources; follow symlinks. Bare
`helpers/`, `references/`, and template paths are relative to that real skill
directory. A path written as `skills/<name>/...` means the installed `<name>`
skill's directory from the agent's skill catalog, not a path in the user's project.
Locate each dependency by its public skill name; copied skills need not be siblings.
If a dependency is absent, report the missing skill and install it before that step.
Shared writing files are bundled in `how-to-write-ideas-report/references/`.

# Flow

Autonomous CDCL-style search for **one hard, testable goal**. Unlike `brainstorm-ideas` (open-ended and collaborative), `how-to-flow` locks onto a single target and iterates — decide a `what-if` condition, propagate consequences, learn a general conflict clause from every dead end, backjump non-chronologically to the real culprit, and pivot at most three times when stuck.

## Preflight gate (pass before Trial 1)

1. **Testable goal.** State `GOAL` in one sentence alongside an unambiguous **success test**. If the goal has no falsifiable test and context does not settle it, ask the user **one** sharp clarifying question before starting; once testable, run autonomously.
2. **Sweep known facts first.** Assuming something that was knowable up front is a self-inflicted dead end. Load constraints from the conversation, `<project>/.knowledge/INDEX.md` + `NOTES.md` when present (KB-optional), and relevant repo files.
3. **Initialize the journal.** Create `docs/flow/<goal-slug>.md` from `skills/how-to-flow/journal-template.md`, recording `GOAL`, the success test, initial levers, known facts, and initial distance. The journal is the solver's clause store and survives context compaction: **append one terse block after every trial, without exception**.

## State tracked in `docs/flow/<goal-slug>.md`

- `GOAL` and `GOAL_STACK` (active subgoals pushed by recursive `what-if` moves)
- `TRAIL` (active assumptions and propagated facts, tagged by decision level)
- `NOTES` (learned clauses `{X, Y} => dead end because Z`, kept across all backjumps and pivots)
- `distance` to `GOAL` and `no_progress` (consecutive trials without distance drop)

## Search loop

Repeat one trial per iteration until `SOLVED`, `PIVOTED-SOLVED`, or `EXHAUSTED`:

1. **Assess.** Check `TRAIL` against the active goal's test. When a pushed subgoal on `GOAL_STACK` satisfies its test, pop it, record the established lemma on `TRAIL`, and resume the parent goal; when the top-level `GOAL` appears solved, run **Final check** below before declaring `SOLVED`.
2. **Choose and execute one move:**
   - **`what-if` (Decide).** Pick an untried condition `C` maximizing distance drop × tractability, prioritizing variables involved in recent conflicts (VSIDS). If `C` does not bring `GOAL` closer, discard it and record why in `NOTES`. If `C` is both closer and easier than `GOAL`, push `C` onto `GOAL_STACK` as a subgoal; if closer but no easier, record it as a tentative reframing at a new decision level.
   - **`simulate` (Propagate).** Push forced and strongly implied consequences forward several steps, watching for symmetries, invariants, or contradictions. On wide forks where 2 to 3 continuations carry real uncertainty and high value, dispatch one subagent per branch, adopt the winner, and record every losing branch's dead end in `NOTES`.
   - **`analyze -> note -> backjump` (Conflict learning).** On a contradiction or diverging branch, isolate the *minimal* subset of `TRAIL` assumptions responsible, write a reusable clause into `NOTES`, and backjump directly to the deepest decision level consistent with that clause (never one blind step at a time).
   - **`pivot` (Meta-restart, `no_progress >= 3`, max 3 pivots).** Question feasibility, check whether an equally valuable reachable goal exists, or relax/specialize `GOAL`. Keep all `NOTES`, reset `TRAIL`, log the pivot rationale, and continue.
3. **Log and update.** Append the trial to `docs/flow/<goal-slug>.md`; reset `no_progress = 0` if `distance` dropped, else increment by 1.

## Final check (mandatory before `SOLVED`)

The final trial is always a forward `simulate` verification pass over the candidate solution, never a decision:

- **Clear and actionable:** every proof step, construction, or implementation detail is explicit, with no hand-waving.
- **Satisfies the original test and all `NOTES`:** verify against the success test and confirm no learned dead-end clause still fires.

Any gap counts as a conflict: log the clause in `NOTES`, backjump, and continue searching.

## Termination

Always fill in the journal's closing outcome section before returning:

- **`SOLVED`** — final check passes on the original `GOAL`; write the solution and reasoning trail into the journal's closing section and report it.
- **`PIVOTED-SOLVED`** — final check passes on a pivoted goal; record and report both what was solved and the exact remaining gap to the original `GOAL`.
- **`EXHAUSTED`** — still blocked after 3 pivots (or when conflicts stop teaching anything new); write the closing summary and report the best partial result, the map of learned `NOTES`, and what specific external fact, experiment, or tool would unblock the search (a human decision point).
