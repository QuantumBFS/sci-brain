// Research proposal / ideas report template.
// Copy beside a bibliography copied from .knowledge/references.bib as references.bib,
// update `#bibliography("references.bib", ...)`, and replace all @Example2024 /
// @Example2025 placeholder citations. For non-Latin / CJK text, pass an installed
// CJK-capable font via `--input body-font="Noto Serif CJK SC"`.
//
// Compile:
//   typst compile articles/YYYY-MM-DD-topic-ideas-report.typ
// Headless / bundled-font build:
//   typst compile --ignore-system-fonts --input heading-font="Libertinus Serif" template.typ

#import "@preview/cetz:0.4.2": canvas, draw

// ==================== PROPOSAL METADATA ====================
#let kicker = [RESEARCH PROPOSAL · TARGET VENUE · DRAFT FOR DISCUSSION]
#let proposal_title = [TODO: State the concrete outcome or gain in the title, not the activity]
#let short_title = [Research proposal]
#let proposal_stage = [draft for discussion]
#let proposal_date = [2026-12-13]

// ==================== TYPOGRAPHY & PALETTE ====================
#let ink = rgb("173345")
#let muted = rgb("586673")
#let accent = rgb("67558c")
#let tint = rgb("f1eef7")
#let rule = rgb("d6dce3")
#let warm = rgb("a5532a")

#let input_body = sys.inputs.at("body-font", default: none)
#let input_head = sys.inputs.at("heading-font", default: none)
#let serif = if input_body != none { (input_body, "Libertinus Serif") } else { ("Libertinus Serif",) }
#let sans = if input_head != none { (input_head, "Libertinus Serif") } else { ("Avenir Next", "Helvetica Neue", "Libertinus Serif") }
#let sans_text(body, ..args) = text(font: sans, ..args, body)

#set document(title: proposal_title)
#set page(
  paper: "a4",
  margin: (x: 14mm, top: 13mm, bottom: 14mm),
  footer: context {
    set text(font: sans, size: 7.2pt, fill: muted)
    grid(
      columns: (1fr, auto),
      gutter: 12pt,
      [#short_title · #proposal_stage · #proposal_date],
      counter(page).display(),
    )
  },
)

#set text(font: serif, size: 9.2pt, fill: ink)
#set par(justify: true, leading: 0.5em, spacing: 0.62em)
#set heading(numbering: none)
#show heading: set text(font: sans, weight: "bold")
#show heading.where(level: 1): it => block(sticky: true, above: 0.88em, below: 0.45em, text(size: 10pt, fill: ink, it.body))
#show heading.where(level: 2): it => block(sticky: true, above: 0.65em, below: 0.3em, text(size: 9pt, fill: accent, it.body))
#show link: set text(fill: accent)
#show figure.caption: set text(size: 7.9pt, fill: muted)
#set figure(gap: 5pt)
#set list(indent: 0.6em, body-indent: 0.4em, spacing: 0.42em, marker: text(fill: accent, "•"))
#set enum(indent: 0.6em, body-indent: 0.4em, spacing: 0.42em)

// ==================== REUSABLE PROPOSAL HELPERS ====================

// Tinted callout block for Why-hard/What-new, risk rating, and Go/Hope/Pivot signals.
#let callout(body) = block(
  width: 100%,
  breakable: true,
  fill: tint,
  inset: (x: 5.5pt, y: 4.5pt),
  radius: 1.5pt,
  above: 0.55em,
  below: 0.55em,
)[
  #set par(justify: false, leading: 0.46em)
  #set text(size: 8.6pt)
  #body
]

// Provenance tag naming whether a number is measured in a paper, computed by our
// model, or a back-of-envelope estimate.
#let source_tag(kind) = {
  assert(
    kind in ("PAPER", "MODEL", "ESTIMATE"),
    message: "source_tag: kind must be \"PAPER\", \"MODEL\", or \"ESTIMATE\", got " + repr(kind),
  )
  let (bg, fg) = if kind == "PAPER" {
    (rgb("e8f1f5"), ink)
  } else if kind == "MODEL" {
    (tint, accent)
  } else {
    (rgb("fbf0ea"), warm)
  }
  box(
    fill: bg,
    inset: (x: 3.2pt, y: 1.1pt),
    radius: 1.5pt,
    baseline: 0.08em,
    sans_text(size: 6.4pt, weight: "bold", fill: fg, kind),
  )
}

// Shape-checked paginating table with repeating header row.
#let proposal_table(columns, headers, rows) = {
  assert(
    headers.len() == columns.len(),
    message: "proposal_table: " + str(headers.len()) + " headers but " + str(columns.len()) + " columns",
  )
  for (i, row) in rows.enumerate() {
    assert(
      row.len() == columns.len(),
      message: "proposal_table: row " + str(i + 1) + " has " + str(row.len()) + " cells but the table has " + str(columns.len()) + " columns",
    )
  }
  set text(size: 8pt)
  set par(justify: false, leading: 0.42em)
  table(
    columns: columns,
    align: left + top,
    inset: (x: 3.8pt, y: 3pt),
    stroke: (x, y) => (bottom: if y == 0 { 0.6pt + accent } else { 0.4pt + rule }),
    fill: (x, y) => if y == 0 { tint } else { none },
    table.header(repeat: true, ..headers.map(h => sans_text(weight: "bold", size: 7.3pt, h))),
    ..rows.flatten(),
  )
}

// Explicit Go / Hope / Pivot decision gate for the minimum viable experiment.
#let decision_box(go: [], hope: [], pivot: []) = block(
  width: 100%,
  breakable: true,
  fill: tint,
  inset: (x: 5.5pt, y: 4.5pt),
  radius: 1.5pt,
  above: 0.55em,
  below: 0.55em,
)[
  #set par(justify: false, leading: 0.46em)
  #set text(size: 8.6pt)
  *Go.* #go \
  *Hope.* #hope \
  *Pivot.* #pivot
]

// Full-width proposal opening before the two-column technical body.
#let proposal_header(
  kicker_line: kicker,
  title: proposal_title,
  scope: [],
  pitch: [],
  hard: [],
  new: [],
) = {
  block(breakable: false, below: 0.45em)[
    #set par(justify: false, leading: 0.24em)
    #sans_text(size: 7.4pt, weight: "bold", fill: accent)[#kicker_line]
    #v(2.5pt)
    #sans_text(size: 15.5pt, weight: "bold", fill: ink)[#title]
    #v(3pt)
    #sans_text(size: 8pt, fill: muted)[#scope]
    #v(3.5pt)
    #line(length: 100%, stroke: 0.5pt + rule)
  ]
  pitch
  callout[
    *Why it is hard.* #hard \
    *What is new.* #new
  ]
}

// ==================== PROPOSAL BODY (REPLACE PLACEHOLDERS) ====================

#proposal_header(
  scope: [TODO: One-line setup naming the system or method, what existing hardware or code it reuses, and the baseline references @Example2024.],
  pitch: [
    TODO: State the baseline bottleneck with concrete numbers @Example2024, the single research question and proposed move @Example2025, and how quickly the first test decides whether it works. Write numbers before adjectives so a collaborator sees the stake in four sentences.
  ],
  hard: [
    TODO: Name the coupled physical, mathematical, or algorithmic constraints that stop naive fixes from working, and state which parameters interact.
  ],
  new: [
    TODO: State the exact novelty claim: what prediction, representation, or measurement has not been reported, and what reusable artifact or paper results even if the primary bet misses.
  ],
)

#columns(2, gutter: 6mm)[

= 1. What we gain and why now

TODO: Explain why this gain matters rather than chasing a vanity metric, what recent result or tool unlocked it now @Example2025, and why your background or codebase gives a specific advantage.

#proposal_table(
  (1.25fr, auto, auto),
  ([Metric or cost], [Baseline today], [Proposed]),
  (
    ([Primary figure of merit], [50 % @Example2024], [80 to 90 % #source_tag("MODEL")]),
    ([Stages or runtime], [4 passes, 5 s], [1 pass, 1.5 s #source_tag("ESTIMATE")]),
    ([New hardware or compute], [n/a], [none for first test]),
  ),
)

= 2. The idea

TODO: State the mechanism directly and name any cross-field connection it borrows @Example2025. Include a compact figure only when a curve, energy landscape, or reduction makes the working window concrete (@fig-window).

#figure(
  canvas(length: 1mm, {
    import draw: *
    let W = 62
    let H = 26
    let X(r) = (r - 2) / 10 * W
    let Y(v) = (v + 10) / 40 * H
    rect((0, Y(4)), (W, Y(14)), fill: tint, stroke: none)
    rect((0, 0), (W, H), stroke: 0.4pt + rule)
    for r in (2, 4, 6, 8, 10, 12) {
      line((X(r), 0), (X(r), -0.8), stroke: 0.4pt + muted)
      content((X(r), -2.5), text(size: 6.3pt, fill: muted, str(r)))
    }
    for v in (-10, 0, 10, 20, 30) {
      line((0, Y(v)), (-0.8, Y(v)), stroke: 0.4pt + muted)
      content((-3.4, Y(v)), text(size: 6.3pt, fill: muted, str(v)))
    }
    line((0, Y(0)), (W, Y(0)), stroke: 0.35pt + rule)
    let pts = range(0, 51).map(i => {
      let r = 3.46 + i * 8.54 / 50
      let val = 5600 / calc.pow(r, 3) - 71000 / calc.pow(r, 5)
      (X(r), Y(val))
    })
    line(..pts, stroke: 1pt + accent)
    let base_pts = range(0, 41).map(i => {
      let r = 4.2 + i * 7.8 / 40
      (X(r), Y(-420 / calc.pow(r, 3)))
    })
    line(..base_pts, stroke: (paint: warm, thickness: 0.8pt, dash: "dashed"))
    content((X(9.3), Y(11.6)), text(size: 6.1pt, fill: accent, [working window, 4 to 14]))
    content((X(5.2), Y(26.2)), text(size: 6.1pt, fill: ink, [barrier peak]))
    content((X(8.6), Y(-4.2)), text(size: 6.1pt, fill: warm, [baseline branch]))
    content((W / 2, -5.5), text(size: 6.5pt, fill: muted, [control parameter]))
    content((-8.2, H / 2), angle: 90deg, text(size: 6.5pt, fill: muted, [response]))
  }),
  caption: [TODO: Replace with the quantitative working window, reduction, or architecture diagram for this proposal @Example2025.],
) <fig-window>

= 3. Why it should work

#proposal_table(
  (0.85fr, 1.65fr),
  ([Support], [Evidence]),
  (
    ([Analogous regime], [TODO: Closest published demonstration and its measured numbers @Example2024 #source_tag("PAPER").]),
    ([Scaling estimate], [TODO: Our preliminary calculation of the rate, error budget, or bound #source_tag("ESTIMATE").]),
    ([Model check], [TODO: Agreement between our prototype script and a known benchmark @Example2025 #source_tag("MODEL").]),
    ([No failure on record], [TODO: Confirm prior papers used the old route rather than reporting a failure here @Example2024.]),
  ),
)

= 4. What could stop it

#callout[
  *How we rate the risk.* TODO: Give an honest judgment of success probability and state which assumption is weakest, whether the numbers rest on indirect analogies or unvalidated rates, and why the first test is still worth its small cost.
]

- *TODO failure mode one.* Name the physical or algorithmic mechanism, its estimated size, and what mitigation exists @Example2024.
- *TODO failure mode two.* Name the second bottleneck and how the first test exposes it before full investment @Example2025.

= 5. Minimum viable experiment

TODO: Specify the smallest, cheapest test that falsifies or validates the core mechanism on existing data, code, or hardware before building the full system. Name the exact inputs varied and the one observable judged.

#decision_box(
  go: [TODO: Concrete quantitative threshold proving the core mechanism works.],
  hope: [TODO: Partial signal showing the mechanism is active but gated by a secondary tunable loss.],
  pivot: [TODO: Quantitative failure bound that kills this route and still yields a publishable or reusable diagnostic.],
)

= 6. Plan and target venue

+ *Step 1 (Weeks 1 to 2).* Run the minimum viable experiment above and record the raw loss or error curve.
+ *Step 2 (Weeks 3 to 6).* Fit or refine the full model against Step 1 and test the predicted optimum out of sample.
+ *Step 3 (Weeks 7 to 10).* Benchmark end-to-end against the strongest baseline @Example2024.

*What gets published and target venue.* TODO: Name the target journal or conference, what result anchors the paper if *Go* holds, and what diagnostic dataset or impossibility bound remains publishable if *Pivot* triggers.

= Where the numbers come from

TODO: Separate numbers quoted from cited papers (#source_tag("PAPER")), numbers computed by our own simulation or solver (#source_tag("MODEL")), and order-of-magnitude estimates (#source_tag("ESTIMATE")). Name any effects the current estimate leaves out so collaborators know what not to over-trust.

#bibliography("template.bib", title: "References", style: "ieee")
]
