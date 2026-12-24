// One-page manuscript review report template for `review-paper`.
// Copy beside the manuscript as `review-YYYY-MM-DD.typ` and replace all `TODO`
// placeholders with findings grounded in the manuscript, verified bibliography
// metadata, and rendered figures.
// For non-Latin / CJK text, pass an installed CJK-capable font via
// `--input body-font="Noto Serif CJK SC"`.
//
// Compile:
//   typst compile review-YYYY-MM-DD.typ review-YYYY-MM-DD.pdf
// Headless / bundled-font build:
//   typst compile --ignore-system-fonts --input heading-font="Libertinus Serif" review-YYYY-MM-DD.typ review-YYYY-MM-DD.pdf

// ==================== REVIEW METADATA ====================
#let kicker = [MANUSCRIPT REVIEW REPORT · 0 TO 5 SCORECARD & SINGLE-PASS AUDIT]
#let manuscript_title = [TODO: Exact manuscript title under review]
#let manuscript_meta = [Authors: TODO · Source: `main.tex`, `refs.bib`, N figures · Target: TODO venue or page ceiling]
#let review_date = [TODO: YYYY-MM-DD]

// ==================== TYPOGRAPHY & PALETTE ====================
#let input_body = sys.inputs.at("body-font", default: none)
#let input_head = sys.inputs.at("heading-font", default: none)
#let serif = if input_body != none { (input_body, "Libertinus Serif") } else { ("Libertinus Serif",) }
#let sans = if input_head != none { (input_head, "Libertinus Serif") } else { ("Avenir Next", "Helvetica Neue", "Libertinus Serif") }
#let mono = "DejaVu Sans Mono"
#let sans_text(body, ..args) = text(font: sans, ..args, body)

#let ink = rgb("173345")
#let muted = rgb("586673")
#let accent = rgb("1b6e53")
#let accent_bg = rgb("eaf4f0")
#let blue = rgb("1e40af")
#let blue_bg = rgb("dbeafe")
#let warm = rgb("9a4a1e")
#let warm_bg = rgb("fef3c7")
#let issue_fg = rgb("991b1b")
#let issue_bg = rgb("fee2e2")
#let plum = rgb("5b4682")
#let plum_bg = rgb("f1eef7")
#let panel_bg = rgb("f7f9fa")
#let rule = rgb("d6dce3")

#set document(title: [Manuscript review: #manuscript_title])
#set page(
  paper: "us-letter",
  margin: (x: 12.5mm, top: 10mm, bottom: 10.5mm),
  footer: context {
    set text(font: sans, size: 7pt, fill: muted)
    line(length: 100%, stroke: 0.4pt + rule)
    v(2pt)
    grid(
      columns: (1fr, auto, 1fr),
      align: (left, center, right),
      [Manuscript review · #manuscript_title],
      [#review_date],
      [Page #counter(page).display("1 / 1", both: true)],
    )
  },
)

#set text(font: serif, size: 8.2pt, fill: ink)
#set par(justify: true, leading: 0.45em, spacing: 0.50em)
#set list(indent: 0.35em, body-indent: 0.38em, spacing: 0.36em, marker: text(fill: accent, "•"))
#show raw: set text(font: mono, size: 7.35pt, hyphenate: false, ligatures: false)
#show heading: set text(font: sans, weight: "bold")
#show heading.where(level: 1): it => block(sticky: true, above: 0.62em, below: 0.32em)[
  #text(size: 9.1pt, fill: ink)[#it.body]
  #v(-0.42em)
  #line(length: 100%, stroke: 0.65pt + accent)
]

// ==================== REUSABLE REVIEW HELPERS ====================

#let fmt_score(s) = {
  let tenths = int(calc.round(s * 10))
  let whole = calc.quo(tenths, 10)
  let frac = calc.rem(tenths, 10)
  str(whole) + "." + str(frac)
}

#let score_color(s) = if s >= 4.2 {
  (accent_bg, accent)
} else if s >= 3.6 {
  (blue_bg, blue)
} else if s >= 2.5 {
  (warm_bg, warm)
} else {
  (issue_bg, issue_fg)
}

// Status badge for audit rows: use VERIFIED / ISSUE / DECISION on read-only reviews,
// and add FIXED / COMMENT when opt-in edits or source comments are applied.
#let state_pill(kind) = {
  assert(
    kind in ("VERIFIED", "ISSUE", "FIXED", "COMMENT", "DECISION"),
    message: "state_pill: kind must be \"VERIFIED\", \"ISSUE\", \"FIXED\", \"COMMENT\", or \"DECISION\", got " + repr(kind),
  )
  let (bg, fg) = if kind == "VERIFIED" {
    (accent_bg, accent)
  } else if kind == "ISSUE" {
    (issue_bg, issue_fg)
  } else if kind == "FIXED" {
    (blue_bg, blue)
  } else if kind == "COMMENT" {
    (warm_bg, warm)
  } else {
    (plum_bg, plum)
  }
  box(
    fill: bg,
    inset: (x: 3.3pt, y: 1.05pt),
    radius: 1.8pt,
    baseline: 0.08em,
    sans_text(size: 6.1pt, weight: "bold", fill: fg, kind),
  )
}

// Top 0 to 5 scorecard strip covering overall quality and the four review questions.
#let score_strip(overall: (score: 4.0, note: []), sections: ()) = {
  assert(
    type(overall.score) in (int, float) and overall.score >= 0 and overall.score <= 5,
    message: "score_strip: score must lie in [0, 5], got " + repr(overall.score),
  )
  assert(sections.len() >= 1, message: "score_strip: sections must not be empty")
  for (i, sec) in sections.enumerate() {
    assert(
      type(sec.score) in (int, float) and sec.score >= 0 and sec.score <= 5,
      message: "score_strip: section " + str(i + 1) + " score must lie in [0, 5], got " + repr(sec.score),
    )
  }
  let cells = ((label: [Overall quality], score: overall.score, note: overall.note, primary: true),) + sections.map(s => (
    label: s.label,
    score: s.score,
    note: s.note,
    primary: false,
  ))
  grid(
    columns: cells.map(_ => 1fr),
    gutter: 4.5pt,
    ..cells.map(c => {
      let (bg, fg) = score_color(c.score)
      let s_str = fmt_score(c.score)
      block(
        width: 100%,
        fill: if c.primary { bg } else { panel_bg },
        stroke: 0.45pt + if c.primary { fg } else { rule },
        inset: (x: 5pt, y: 3.6pt),
        radius: 2pt,
      )[
        #set par(justify: false, leading: 0.28em)
        #grid(
          columns: (1fr, auto),
          align: (left + horizon, right + horizon),
          sans_text(size: 6.55pt, weight: "bold", fill: muted)[#c.label],
          sans_text(size: 8.1pt, weight: "bold", fill: fg)[#s_str#text(size: 6.3pt, fill: muted, " / 5")],
        )
        #v(2pt)
        #box(width: 100%, height: 3.2pt, fill: rgb("e2e8f0"), radius: 1pt)[
          #place(left + top, rect(width: c.score / 5.0 * 100%, height: 3.2pt, fill: fg, radius: 1pt))
        ]
        #v(2pt)
        #sans_text(size: 6.35pt, fill: ink)[#c.note]
      ]
    })
  )
}

// Section heading with a 0 to 5 progress bar, score pill, and opening verdict line.
#let scored_section(title, score, verdict) = {
  assert(
    type(score) in (int, float) and score >= 0 and score <= 5,
    message: "scored_section: score must lie in [0, 5], got " + repr(score),
  )
  let (bg, fg) = score_color(score)
  let s_str = fmt_score(score)
  block(sticky: true, above: 0.50em, below: 0.20em)[
    #grid(
      columns: (1fr, auto, auto),
      gutter: 4.5pt,
      align: (left + horizon, right + horizon, right + horizon),
      sans_text(size: 8.2pt, weight: "bold", fill: accent)[#title],
      box(width: 28pt, height: 4.2pt, fill: rgb("e2e8f0"), radius: 1.2pt)[
        #place(left + top, rect(width: score / 5.0 * 28pt, height: 4.2pt, fill: fg, radius: 1.2pt))
      ],
      box(
        fill: bg,
        inset: (x: 3.8pt, y: 1.2pt),
        radius: 1.8pt,
        sans_text(size: 6.5pt, weight: "bold", fill: fg)[#s_str / 5],
      ),
    )
    #v(1.2pt)
    #text(size: 7.75pt, weight: "bold", fill: ink)[Score #s_str / 5: #verdict]
  ]
}

// Shape-checked paginating audit table with repeating header row.
#let audit_table(
  rows,
  columns: (1.12fr, 2.02fr, auto),
  headers: ([Check area], [Finding or action], [State]),
) = {
  assert(
    headers.len() == columns.len(),
    message: "audit_table: " + str(headers.len()) + " headers but " + str(columns.len()) + " columns",
  )
  for (i, row) in rows.enumerate() {
    assert(
      row.len() == columns.len(),
      message: "audit_table: row " + str(i + 1) + " has " + str(row.len()) + " cells but the table has " + str(columns.len()) + " columns",
    )
  }
  set text(size: 7.25pt)
  set par(justify: false, leading: 0.36em)
  table(
    columns: columns,
    align: (col, _) => if col == columns.len() - 1 { center + horizon } else { left + top },
    inset: (x: 3.4pt, y: 2.2pt),
    stroke: (x: none, y: 0.35pt + rule),
    fill: (_, y) => if y == 0 { accent_bg } else if calc.even(y) { panel_bg } else { white },
    table.header(repeat: true, ..headers.map(h => sans_text(weight: "bold", size: 6.9pt, fill: ink, h))),
    ..rows.flatten(),
  )
}

// Optional zero-dependency horizontal bar chart for quantitative evidence comparisons.
#let metric_bars(title: [], max_val: 1.0, items: (), caption: none) = {
  assert(max_val > 0, message: "metric_bars: max_val must be > 0")
  let tone_map = (
    muted: (rgb("94a3b8"), muted),
    subtle: (rgb("cbd5e1"), muted),
    warm: (warm, warm),
    accent: (accent, accent),
    blue: (blue, blue),
  )
  for (i, it) in items.enumerate() {
    assert(it.len() == 4, message: "metric_bars: item " + str(i + 1) + " must be (label, value, tone, tag)")
    assert(it.at(1) >= 0, message: "metric_bars: item " + str(i + 1) + " value must be >= 0")
    assert(it.at(2) in tone_map, message: "metric_bars: unknown tone " + repr(it.at(2)))
  }
  block(
    width: 100%,
    fill: panel_bg,
    stroke: 0.45pt + rule,
    inset: (x: 6pt, y: 4.5pt),
    radius: 2pt,
    above: 0.28em,
    below: 0.3em,
  )[
    #set par(justify: false, leading: 0.35em)
    #sans_text(size: 7.2pt, weight: "bold", fill: ink)[#title]
    #v(2.6pt)
    #for (lbl, val, tone, tag) in items [
      #{
        let (bar_col, tag_col) = tone_map.at(tone)
        let frac = calc.min(1.0, val / max_val)
        grid(
          columns: (1.16fr, 1.45fr),
          gutter: 4pt,
          align: (left + horizon, left + horizon),
          text(size: 7.05pt, fill: ink)[#lbl],
          box(width: 100%)[
            #grid(
              columns: (frac * 55%, auto),
              gutter: 3.5pt,
              align: (left + horizon, left + horizon),
              rect(width: 100%, height: 5.2pt, radius: 1.2pt, fill: bar_col),
              sans_text(size: 6.55pt, weight: "bold", fill: tag_col)[#tag],
            )
          ],
        )
      }
      #v(2pt)
    ]
    #if caption != none [
      #v(0.8pt)
      #text(size: 6.85pt, fill: muted)[#caption]
    ]
  ]
}

// Full-width report opening before the balanced two-column review body.
#let review_header(
  kicker_line: kicker,
  title: manuscript_title,
  meta: manuscript_meta,
  overall: (score: 4.0, note: []),
  sections: (),
  summary: [],
) = {
  block(breakable: false, below: 0.34em)[
    #set par(justify: false, leading: 0.24em)
    #sans_text(size: 7.0pt, weight: "bold", fill: accent)[#kicker_line]
    #v(1.8pt)
    #sans_text(size: 13.3pt, weight: "bold", fill: ink)[#title]
    #v(2pt)
    #sans_text(size: 7.5pt, fill: muted)[#meta]
    #v(2.4pt)
    #line(length: 100%, stroke: 0.5pt + rule)
  ]
  block(breakable: false, below: 0.34em)[
    #score_strip(overall: overall, sections: sections)
  ]
  block(
    width: 100%,
    fill: panel_bg,
    stroke: (left: 2.4pt + accent, rest: 0.45pt + rule),
    inset: (x: 7pt, y: 4.2pt),
    radius: 2pt,
    below: 0.30em,
  )[
    #set par(justify: true, leading: 0.40em)
    #summary
  ]
}

// ==================== REVIEW BODY (REPLACE PLACEHOLDERS) ====================

#review_header(
  overall: (score: 4.0, note: [Clear niche, one ablation gap]),
  sections: (
    (label: [Value & framing], score: 4.0, note: [Credible practical path]),
    (label: [Correctness & repro.], score: 4.5, note: [Verified math & archive]),
    (label: [Evidence strength], score: 3.5, note: [Baseline confound]),
    (label: [Writing & figures], score: 4.0, note: [Clean prose, minor fixes]),
  ),
  summary: [
    *Summary.* Overall score is *4.0 / 5*: TODO state the core contribution, what was verified independently across equations, code or data archives, and bibliography records, and the one or two highest-leverage fixes needed before submission. Keep the whole report on a single page so authors can triage everything at a glance.
  ],
)

#grid(
  columns: (1.03fr, 0.97fr),
  gutter: 5.5mm,
  align: top,
  [
    = 1. Four-question review

    #scored_section([Value and framing], 4.0, [TODO: One-line judgment on real-world or scientific value and framing.])
    TODO: Assess whether the work solves a real problem, stands on a credible path toward practical impact, or deepens human understanding of nature, and state the honest scope boundary.

    TODO: Check whether the abstract and main figure surface the flagship contribution accurately, naming any unbacked headline claim or mechanism hidden by a simplified overview diagram.

    #scored_section([Correctness and reproducibility], 4.5, [TODO: One-line judgment on mathematical, citation, and reproducibility audit.])
    TODO: Report independent checks of equations, numerical ratios, symbol definitions before use, and terms left unexpanded on first appearance, citing exact manuscript locations.

    TODO: Summarize `verify_bib.py`, CrossRef, or Semantic Scholar checks across all bibliography entries and URLs, and list any missing hardware, hyperparameter, seed, or data-filtering details required to reproduce the results from text.

    #scored_section([Evidence strength], 3.5, [TODO: One-line judgment on how strongly the data backs the claimed gains.])
    TODO: Test each claimed contribution against the data, baselines, error bars, and sample counts. Flag confounded baselines, excluded runs, single-seed sweeps, or analytical claims that lack an empirical test, and name the smallest ablation that closes the gap.

    #scored_section([Writing and AI signatures], 4.0, [TODO: One-line judgment on prose clarity, figure legibility, and AI tells.])
    TODO: Judge prose clarity section by section, calling out overloaded sentences, promotional wording, paired em-dashes, or formulaic contrasts alongside strong passages. Inspect rendered figure rasters for generative artifacts, axis breaks, marker occlusion, and redundant banners.
  ],
  [
    = 2. Verification and audit scorecard

    #audit_table((
      ([Equations & proofs], [TODO: Verified equations, theorems, and table arithmetic], state_pill("VERIFIED")),
      ([Bibliography & links], [TODO: Screened all `.bib` records, DOIs, and live URLs], state_pill("VERIFIED")),
      ([Notation & definitions], [TODO: Flagged symbols or terms used before definition], state_pill("ISSUE")),
      ([Baseline isolation], [TODO: Named control or ablation needed to isolate gain], state_pill("ISSUE")),
      ([Hardware & seeds], [TODO: Listed missing device, precision, or seed metadata], state_pill("ISSUE")),
      ([Figures & captions], [TODO: Checked main-figure framing, axes, and overlaps], state_pill("ISSUE")),
      ([Scope & citations], [TODO: Open framing or bibliography choice for authors], state_pill("DECISION")),
    ))

    #metric_bars(
      title: [TODO: Quantitative baseline vs. proposed breakdown],
      max_val: 1.80,
      items: (
        ([Baseline reference], 1.00, "muted", [1.00×]),
        ([Intermediate control], 1.16, "warm", [1.16× runner gain]),
        ([Proposed method median], 1.42, "accent", [1.42× combined]),
      ),
      caption: [TODO: Replace with the key quantitative comparison or delete `metric_bars` when no numeric decomposition applies.],
    )

    = 3. Priority actions and author decisions

    - *TODO priority experiment or ablation.* State the concrete control, error table, or failure-mode breakdown that strengthens Question 3 most directly.
    - *TODO reproducibility and notation cleanup.* List exact equations, hardware flags, or symbol introductions to add in text.
    - *TODO figure and prose polish.* Name the highest-leverage visual fix on the flagship plot and any section needing sentence-level tightening.
    - *TODO open author decision.* Frame trade-offs involving claim scope, uncited references, or venue page limits without guessing author intent.
  ],
)
