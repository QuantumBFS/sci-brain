# Stage 4: Run (the loop)

The loop. Protocol per attempt: `../attempt-protocol.md`. Living campaign
status report: `../reflection-template.md` + `../../template.typ`.
Configuration from `research/STATE.md`: `time_limit_seconds`,
`authorized_attempts`, `next_attempt`, `next_cycle`.

## Entry check — refuse to start otherwise

Both `survey_gate` and `validator_gate` must read `passed` in
`research/STATE.md`, and their artifacts must verify on disk (CATALOG.md,
INSIGHTS.md `## Selected`, validator manifest with self-test results). If
not, refuse and route back through the `autoresearch` dispatcher. A missing
gate is never worked around; a user-approved exception goes into
`overrides:` in STATE.md first.

## Hard rules (non-negotiable during the loop)

1. Every attempt in its own `.worktrees/attempt-NNN/` with a `LOG.md`.
2. Every scored run goes through the validator CLI; nothing else counts.
3. Hard wall-clock limit `time_limit_seconds` on every scored run.
4. Holdout labels never enter design context — only aggregate validator
   output.
5. Crashes/timeouts are recorded failures, never silently retried.

## Cycle

0. **Stuck?** Skip on cycle 1. **Stuck** means either (a) fewer than 3
   non-trivial candidates survived the novelty and triviality checks of the
   previous planning pass, or (b) two consecutive cycles produced no
   improvement in best dev score. When
   stuck, refresh insights before planning:
   - take the diagnosed bottleneck / root cause from `docs/status_report.typ`
     (falling back to legacy `research/reflections/` if an existing pre-Typst
     campaign has not yet migrated its status report);
   - invoke the `survey` skill scoped to that bottleneck (or
     `how-to-download-ref` for specific IDs already known) into
     `<project>/.knowledge/`;
   - distill what is new into `research/INSIGHTS.md` under `## Candidate`
     (entry format per `../insights-template.md`). Candidate entries are
     valid grounding for hypotheses immediately — the loop is not blocked
     on user confirmation; they are promoted to Selected or moved to
     Shelved at the next soft gate;
   - record the refresh (query, what was added, what it unblocked) in this
     cycle's update to `docs/status_report.typ`.
   At most one refresh per cycle. Skip the refresh when the previous
   cycle's TODO check in `docs/status_report.typ` already covered the
   diagnosed bottleneck — reuse its findings instead of re-running the same
   query.
   If a refresh adds nothing and the loop is still stuck, the next soft gate
   recommends winding down at `0` trials instead of spending more attempts.
1. **Plan the cycle.** Propose `cycle_size`, suggested 3 to 15 trials, from how
   many genuinely promising ideas survive the filters below, balancing per-trial
   effort and runtime against expected gap closure and goal-directed uncertainty
   reduction.
   Never pad a thin pool. When mid-authorization, never exceed remaining
   `authorized_attempts` and stop early at the soft gate if non-trivial ideas
   run out.

   Generate a surplus of candidate hypotheses (~2× `cycle_size`). `## Selected` entries in `research/INSIGHTS.md` are the
   default grounding, not a fence — `## Candidate` entries (from a
   stuck-triggered refresh, step 0), original ideas, cross-insight
   combinations, and directions from fresh literature search are equally
   welcome; each hypothesis names its source (insight / literature /
   original) in the plan.

   Every **draft** hypothesis must also carry two lines, written before
   it is ranked:
   - **mechanism** — the bottleneck it removes (named from the latest
     reflection's root-cause diagnosis where one exists) and a rough
     effect-size ceiling, stated against the **gap** = GOAL.md threshold −
     current best dev score. "Might help" is not a mechanism.
   - **prior art** — checked against `.knowledge/INDEX.md` +
     `research/INSIGHTS.md` and one quick web search: `none found`, or a
     citation. If the technique is already published *for this problem*,
     the hypothesis is relabeled kind `baseline` (below) — it never
     counts as a draft.
   `improve` states one isolated change on a scored ancestor, the new insight
   or goal-directed uncertainty it tests, and its explainable path to improving
   the score or opening a new possibility toward `GOAL.md`; `debug` inherits its
   ancestor's mechanism.

   Rank candidates by **expected gap closure × distinctness**. Cost is a
   constraint (the attempt must fit `time_limit_seconds`), never a score
   term — ranking on cost is how cheap tweaks crowd out real ideas.
   Promote the top `cycle_size` after three filters. If the filters leave
   fewer genuinely useful candidates, reduce `cycle_size` instead of padding
   the cycle with weak or duplicate work:
   - **Novelty check** — compare each candidate against the hypotheses in
     *all* prior attempts' LOG.md files; a near-duplicate of anything
     already tried is rejected and resampled. Never re-spend an attempt on
     a restated old idea.
   - **Triviality check** — every `draft` and `improve` must propose a new
     mechanism, reflect a new insight, or resolve a specific uncertainty that
     has an explainable path to score improvement or opens a new possibility to
     achieve `GOAL.md`, never arbitrary uncertainty.
     Reject and resample any candidate that chases predictable incremental
     gains such as changing a random seed, nudging grid, model, or iteration
     size, or tweaking a parameter, config, or constant; tests an uncertainty
     with no explainable path toward `GOAL.md`; cannot plausibly close a
     measurable fraction of the gap or open a route to the goal; or applies
     published prior art to this problem without being relabeled `baseline`.
   - **Batch composition** — mix *drafts* (genuinely different approaches)
     with *improvements* (exactly one atomic change to the best-scoring
     known-good ancestor, so the change's effect is measurable), at most
     2 *debug* attempts on a promising-but-broken branch, and at most one
     *baseline* per batch (a reproduction of a published technique,
     scored like any attempt; allowed only while no scored baseline for
     that technique exists in any prior LOG.md). A failing branch that
     exhausts its debug cap is abandoned, not nursed.
   Scope the planning context: drafts see a digest of *sibling* attempts
   (what was tried, what it scored — do something different); improvements
   and debugs see their *ancestral* chain (avoid undo-redo loops). Feed
   forward the failure artifacts (validator `errors[]`, stderr) of the
   previous batch — failures are data.
2. **Confirm the plan.** On cycle 1, or when the user redirected to new ideas
   at the soft gate, request the proposed `cycle_size`, suggested 3 to 15, with
   the effort-versus-gain rationale, the promoted hypotheses naming kind,
   source, mechanism or goal-directed uncertainty, and prior art, and the batch
   composition,
   and ask the user to approve to set `authorized_attempts`. When the user
   already approved the proposed trials at the soft gate, or on later cycles
   within a multi-cycle authorization, execute without a second confirmation
   pause.
3. **Execute** each attempt per `../attempt-protocol.md`.
4. **Reflect.** Update the living campaign status report at
   `docs/status_report.typ` (copying `../../template.typ` on Cycle 1, or on the
   first authorized cycle of an existing pre-Typst campaign while reconstructing
   prior history from `report.json`, `ATTEMPTS.md`, and `attempt-NNN` branches)
   per `../reflection-template.md`, reading this cycle's single-run
   `.worktrees/attempt-NNN/LOG.md` and `report.json` files directly. Markdown
   stays strictly single-run in `LOG.md`; never write per-cycle Markdown files,
   duplicate JSON prose files, HTML pages, or an all-attempts table in the PDF.
   Preserve cumulative history across cycles (all scored points in the
   `cetz-plot` trajectory, active architecture modules, validation gates,
   confirmed root-cause lessons, and blacklisted dead ends), clear prior-cycle
   `NEW`, `NEW PASS` (in both `campaign_plots` and `gate_table`), and `UPDATED`
   tags, and highlight this cycle's new points, modules, newly passed gates,
   lessons, and blacklist additions.

   Before updating the next-round directions in Section 3, resolve the
   **TODO and literature checks** item in Section 2: list the open questions
   this cycle surfaced that `.knowledge/` and `INSIGHTS.md` cannot answer, then
   check them now — invoke the `survey` skill scoped to those items (or
   `how-to-download-ref` for known IDs) into `<project>/.knowledge/`, distill
   what is new into `research/INSIGHTS.md` under `## Candidate`, and record what
   the check found or that an item `remains open`.

   Before updating the next-round `gap_card` blocks, perform a deliberate
   recommendation pass — do not stop at the first plausible continuation.
   Re-read the gap to the `GOAL.md` bar, every lesson and root-cause confidence,
   per-instance evidence, the cumulative blacklist, relevant `INSIGHTS.md` and
   `CATALOG.md` entries, the literature check, the `TODO` check findings, and
   attempt cost. Generate 4 to 6 materially distinct candidates, remove anything
   contradicted by evidence, already tried, weak against the diagnosed
   bottleneck, or merely a parameter tweak, then rank the survivors by expected
   gap closure × distinctness (cost remains a constraint). Put the best 2 to 4
   in Section 3 of `docs/status_report.typ` and mark the top choice
   `recommended: true`. For each direction give: the falsifiable mechanism, a
   2 to 3 sentence justification of the intuition (the specific evidence behind
   it) and the value (what it buys if it works), its relation to prior art and
   prior attempts, the first discriminating attempt, and the result that would
   support or kill it. Recommend winding down at `0` trials when stuck without
   strong ideas. Propose a pivot to `GOAL.md` itself only when trials uncovered
   an extraordinary unexpected finding backed by measured evidence; if the user
   approves a goal pivot, re-confirm the acceptance gate and update the
   validator before running against it.

   Dev-score selection overfits over long runs: if the holdout query budget in
   the validator manifest allows, adjudicate the cycle's top candidate on the
   holdout (aggregate result only) and record it in `docs/status_report.typ`.
   Compile `docs/status_report.pdf` atomically with `typst compile` and check for
   zero warnings per `../reflection-template.md` (non-fatal if `typst` is absent
   on the host; `docs/status_report.typ` is canonical), then subtract this
   cycle's attempts from `authorized_attempts` and increment `next_cycle` in
   `research/STATE.md` before syncing.
5. **Sync.** Commit the cycle's artifacts to the main branch —
   `docs/status_report.typ`, `docs/status_report.pdf` (when freshly compiled),
   `docs/references.bib` (when cited), `research/STATE.md`, any
   `research/INSIGHTS.md` changes, and `research/validator/manifest.json`
   (holdout query log) — then, when a remote
   is configured, push main plus every `attempt-NNN` branch from this cycle
   (each carries its generated code, `LOG.md`, and `report.json`, committed per
   the attempt protocol). This preserves the AI-generated code and results
   off-machine after every cycle. Never push `research/benchmark/private/` — it
   stays gitignored, and holdout results appear only as aggregates in the status
   report. No remote → recommend the user add one, record the skip in
   `docs/status_report.typ`, continue.
6. **Notify (optional).** After reflection and sync, invoke the configured
   `cycle_end_hook` once for the completed cycle, following
   `../cycle-end-hook.md`. Missing or empty means skip. Notify even when
   attempts remain and the next cycle will start autonomously. Hook failures
   are non-fatal; never retry automatically or change the attempt budget.
7. **Soft gate.** Check the remaining `authorized_attempts` recorded in step 4:
   - if any remain, continue autonomously; size the next cycle again from
     surviving non-trivial ideas, effort versus gain, and remaining authorization;
   - if exhausted, or stopped early with no non-trivial ideas left: stop and
     present the report — summarize in the terminal and
     point the user at `docs/status_report.pdf` (when freshly compiled; otherwise
     state clearly that `docs/status_report.typ` is the current source because
     PDF build was skipped or failed) and `docs/status_report.typ` —
     followed by the same **2 to 4 ranked directions** from the report, not a
     newly improvised list. State which direction the agent recommends and why,
     **propose a specific number of trials**, suggested 3 to 15, with the vetted
     non-trivial trial list and effort-versus-gain rationale, and ask the user
     to approve (or amend directions and trial count; 0 = stop, then offer the
     tidy-up in `../tidy-up.md`; free-text amendments welcome). Attempts are the unit the user
     authorizes; never ask them to reason in rounds or cycles — those are
     internal bookkeeping. Insight promotions proposed in the report — including
     every `## Candidate` entry added by a refresh (promote to Selected or move
     to Shelved) — are confirmed here.

## Termination

When the validator reports the GOAL.md bar met on dev instances, run
`validate --instances holdout` once, report both results, set
`stage: done`, and hand off to the user — write-up is out of scope for this
skill (use write-paper).
Before that handoff, complete reflection, sync, and the optional notification
for the final cycle, even if it ended early. Do not notify twice if that
cycle already passed step 6. Status-only requests, report regeneration, and
interrupted cycles do not trigger the hook.
