# Campaign status report guide (`docs/status_report.typ`)

One living campaign report: `docs/status_report.typ`, seeded from
`../template.typ` on Cycle 1 (or on the first authorized cycle update of an
existing pre-Typst campaign by reconstructing cumulative history from existing
`report.json`, `research/ATTEMPTS.md`, `attempt-NNN` branches, and any legacy
reflections without deleting legacy files), updated in place at the end of
every cycle, and compiled to `docs/status_report.pdf`.

## Single-run Markdown boundary and anti-duplication rules

- **Markdown holds single-run records only.** Each attempt writes its own
  `.worktrees/attempt-NNN/LOG.md` (alongside `report.json`) per
  `attempt-protocol.md`. `tidy_attempts.py` writes `research/ATTEMPTS.md` only
  when packing branches during a campaign pause. Never write per-cycle Markdown
  reflections, duplicate JSON prose copies, HTML reports, or a multi-page
  all-attempts table inside the PDF.
- **Keep cumulative history, highlight the latest cycle.** Across cycles, the
  Typst report preserves the full scored trajectory, the active solver
  architecture, every validation gate, confirmed root-cause lessons, and the
  cumulative dead-end blacklist. At the start of each cycle update, clear
  **every** prior-cycle highlight (`state: "new"` or `"updated"` on
  `arch_module`, `state: "new-pass"` -> `"pass"` inside `campaign_plots(gates:
  ...)`, `new-pass-badge` -> `pass-badge` and `new_rows: ()` on `gate_table`,
  `new_attempts` in `campaign_plots` moving into `prior_attempts`, and
  `is_new: true` -> `false` on `lesson_item` and `blacklist_item`), then badge
  only what changed in the completed cycle (`NEW`, `UPDATED`, `NEW PASS`).

## Required sections in `docs/status_report.typ`

### Unified opening (`report_opening`)

Open with a plain title, one quiet metadata line (cycle, attempt range, date,
runtime against `time_limit_seconds`, holdout `spent / budget`), and two concise
prose paragraphs — no dashboard KPI grid and no separate motivation section:

- **`The project.`** Three to four plain sentences covering the domain problem,
  why standard baselines fail quantitatively (with numbers from baselines or
  `research/CATALOG.md`), what single candidate the campaign builds, and the
  `GOAL.md` acceptance bar on the sealed holdout. Refine only when framing
  sharpens; never repeat this pitch below.
- **`This round.`** Three to four sentences with honest denominators (`K of N
  attempts improved the primary metric strictly beyond the pre-cycle best`,
  this cycle's trial count and sizing rationale, attempts used
  and remaining in the current authorization, and any protocol overrides), the
  single most consequential change or falsification this cycle, where the
  campaign now stands (`best <value> vs pre-cycle <value> and baseline`, passing
  gate count), and which localized gaps remain.

### 1. Technical architecture (`arch_module` two-column grid)

Explain how the current best candidate works using two columns of
`arch_module(title, state: ...)` blocks and explicit Typst equations where math
carries the mechanism. Pass `state: "new"` for modules introduced this cycle,
`state: "updated"` for modules modified this cycle, and `state: none` for
unchanged modules carried forward from earlier cycles.

### 2. Campaign trajectory, `cetz-plot` figure, scorecard, and lessons

Start directly with the plot and table — do not repeat the yield prose already
given in `This round.`:

- **Two-panel `cetz-plot` figure (`campaign_plots`).** Move earlier cycles'
  comparable scored `(attempt_id, primary_score)` pairs into `prior_attempts`
  (rendered in muted slate) and put this cycle's scored attempts in
  `new_attempts` (highlighted in blue against the `bar` line). If the primary
  metric definition, dataset, or normalization changed mid-campaign, start the
  plotted trajectory at the new comparable boundary and note the pre-change
  history in the caption rather than mixing incompatible units. Use
  `y_mode: "linear"` whenever scores or thresholds can be zero or negative. In
  the right panel (`gates`), pass each quantitative gate's normalized demand
  ratio (`value / target` for lower-is-better gates, or `target / value` — or
  `value`, `target`, `direction: "max"` — for higher-is-better gates, so `<= 1.0`
  always means passing; keep pure Boolean or zero-denominator guards in
  `gate_table` or pass an explicit normalized ratio), explicit `state` (`"pass"`,
  `"new-pass"`, or `"gap"`), optional `baseline_ratio` diamond, and short
  `value_label`. Include the one-line score formula in the figure caption when
  primary score aggregates multiple terms.
- **Validation gate scorecard (`gate_table`).** One row per acceptance or guard
  gate, listing the bar, current best value, baseline or prior value, and
  `pass-badge`, `new-pass-badge`, or `fail-badge`. Put indices of gates newly
  passed this cycle in `new_rows` so those rows receive accent tinting. Keep
  `gate_table` directly in page flow so long scorecards paginate with repeated
  headers.
- **Cumulative root-cause lessons (`lesson_item`).** For the top improvement and
  for every failed or flat branch this cycle, add a `lesson_item(..., is_new:
  true, confidence: "confirmed" | "suspected")` tracing a why-chain down to an
  actionable root cause:
  - *Observation.* What moved, stayed flat, or crashed, with numbers.
  - *Root cause.* The mechanism. A score is a result, not a cause; keep asking
    why until the answer names a concrete assumption, untouched bottleneck, bug
    class, or regime mismatch you can act on.
  - *Evidence.* Validator `errors[]`, per-instance metrics, and single-run
    `LOG.md` measurements supporting the diagnosis.
  - *Implication.* Blacklist entry, revised assumption, frozen module, or
    insight promotion.
  Keep prior confirmed lessons concise (`is_new: false`) so cumulative learning
  survives across cycles; for any `"suspected"` diagnosis, state what measurement
  or attempt would confirm it. Record unexpected side results worth standalone
  attention with `off_goal: true` so they are preserved without steering the
  next batch.
- **Cumulative dead-end blacklist (`blacklist_item`).** Keep a running list of
  falsified approaches with one-line reasons and attempt citations so later
  cycles never retry them. Mark entries added this cycle with `is_new: true`.
  Note the standing dev-vs-holdout overfitting risk and whether a budgeted
  holdout adjudication was spent this cycle (aggregate metrics only; private
  labels never enter the report).

## TODO and literature checks (complete before ranking next round)

Before updating Section 3, list what this cycle surfaced that `.knowledge/` and
`research/INSIGHTS.md` cannot yet answer: an unexplained residual, a suspected
root cause needing prior art, a method someone may already have published, or a
`Shelved` insight that now fits the bottleneck. Resolve those checks now:

1. Invoke the `survey` skill scoped to those questions (or `how-to-download-ref`
   for specific known arXiv IDs or DOIs) into `<project>/.knowledge/`.
2. Distill new findings into `research/INSIGHTS.md` under `## Candidate` per
   `insights-template.md`.
3. Record in the `TODO and literature checks` paragraph of Section 2 what the
   check found, or mark an item `remains open` (carrying unresolved `remains
   open` items forward into the next cycle until settled). State explicitly when
   nothing required a fresh check.

Only after completing these `TODO` checks, write Section 3.

## Closing remaining gaps and ranked next-round directions (`gap_card`)

Compare the distance to `GOAL.md`, root-cause diagnoses and confidence,
per-instance evidence, the cumulative blacklist, `INSIGHTS.md` and `CATALOG.md`,
and the `TODO` check findings. Generate 4 to 6 materially distinct candidates,
discard any already tried, contradicted by evidence, or trivial parameter
tweaks, and rank the best **2 to 4** directions by expected gap closure times
distinctness (with runtime cost as a constraint). Render them in `gap_card`
blocks (`recommended: true` on rank 1).

For every ranked direction include:

- **Hypothesis and mechanism** — falsifiable, stated against the localized gap.
- **Why promising** — 2 to 3 sentences justifying the intuition and the value.
  First state the intuition from a specific lesson, root cause, validator
  number, or cited paper; then state the value in how much of the gap it closes
  or which competing explanation it rules out.
- **Relation to prior attempts and art** — why it is not a repeat and what it
  borrows or rejects from prior work.
- **First discriminating attempt** — the cheapest attempt that separates this
  mechanism from alternatives.
- **Decision signal** — what validator outcome confirms it, kills it, or forces
  a pivot.

Close Section 3 with **Recommendation**: why the top direction outranks the
alternatives now, the proposed trial count of 3 to 15 balancing promising ideas
against effort and gain for user approval, wind-down at `0` trials when stuck,
or a goal pivot only on extraordinary unexpected findings backed by measured
evidence, plus any
`Candidate` or `Shelved` insight promotions awaiting user confirmation, and the
path to holdout adjudication. When citing papers in prose, copy
`.knowledge/references.bib` to `docs/references.bib` and call
`#bibliography("references.bib", ...)` (do not widen `--root` across sealed
holdout directories).

## Report style

Write like a lab notebook, not a press release. Every sentence must hand the
reader or next planning pass a fact, a number, or a decision.

- Numbers over adjectives. Replace "improved significantly" with the measured
  factor or delta. Mark any unmeasured claim *suspected* or cut it.
- Plain words, active voice. Write "we varied chi", not "chi was varied"; avoid
  AI filler ("delve", "showcase", "landscape", "pivotal", "crucial", "leverage").
- One idea per sentence. Split dense clauses.
- Have opinions. Name which result surprised you and which number you distrust,
  and why.
- Specific beats generic. Cut any sentence that could appear unchanged in
  another project's status report.

## Compile and verify

Compile `docs/status_report.typ` atomically via a temporary PDF before updating
`docs/status_report.pdf`, and verify both a zero exit code and a warning-free
log (unresolved citations or missing fonts emit warnings despite exit 0; avoid
`status` as a variable name because it is read-only in `zsh`):

```sh
LOG=$(mktemp)
TMP_PDF=$(mktemp "${TMPDIR:-/tmp}/status-report.XXXXXX.pdf")
typst compile docs/status_report.typ "$TMP_PDF" >"$LOG" 2>&1; build_rc=$?
cat "$LOG"
grep -Eiq 'unresolved|warning' "$LOG" && build_rc=1
rm -f "$LOG"
if [ "$build_rc" -eq 0 ]; then
  mv "$TMP_PDF" docs/status_report.pdf && echo clean
else
  rm -f "$TMP_PDF"
fi
```

On headless machines without system fonts, pass `--ignore-system-fonts --input
heading-font="Libertinus Serif"`. If compilation fails, fix the Typst error and
retry once; if `typst` is absent or preview packages cannot be fetched offline,
remove or explicitly note any stale prior-cycle `docs/status_report.pdf`, record
the reason in a comment at the top of `docs/status_report.typ`, and tell the
user at the soft gate that `docs/status_report.typ` is current while PDF build
was skipped; PDF compilation must never block a cycle.
