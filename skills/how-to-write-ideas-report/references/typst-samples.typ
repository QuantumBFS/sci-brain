// Compilable Typst, CeTZ, and cetz-plot sample gallery for scientific documents.
//
// Full document starters already live in:
//   - skills/survey/template.typ                  (single-column literature review)
//   - skills/how-to-write-ideas-report/template.typ (two-column quantitative proposal)
//   - skills/autoresearch/template.typ            (living campaign status report)
//
// Standalone figure export:
//   #set page(width: auto, height: auto, margin: 5pt)
// Headless / bundled-font compile:
//   typst compile --ignore-system-fonts --input heading-font="Libertinus Serif" typst-samples.typ
// Multilingual / CJK compile:
//   typst compile --input body-font="Noto Serif CJK SC" --input heading-font="Noto Sans CJK SC" file.typ
//
// Common ecosystem packages:
//   @preview/cetz:0.4.2, @preview/cetz-plot:0.1.3, @preview/algorithmic:1.0.3,
//   @preview/physica:0.9.3, @preview/ctheorems:1.1.2

#import "@preview/cetz:0.4.2": canvas, draw, tree
#import "@preview/cetz-plot:0.1.3": chart, plot

#let input_head = sys.inputs.at("heading-font", default: none)
#let input_body = sys.inputs.at("body-font", default: none)
#let body_font = if input_body != none { (input_body, "Libertinus Serif") } else { ("Libertinus Serif",) }
#let head_font = if input_head != none { (input_head, "Libertinus Serif") } else { ("Avenir Next", "Helvetica Neue", "Libertinus Serif") }

#let ink = rgb("#173345")
#let muted = rgb("#586673")
#let accent = rgb("#1d4ed8")
#let warm = rgb("#b45309")
#let tint = rgb("#eff6ff")
#let rule = rgb("#cbd5e1")

#set page(paper: "a4", margin: (x: 16mm, y: 15mm))
#set text(font: body_font, size: 9.5pt, fill: ink)
#set par(justify: true, leading: 0.52em)
#set math.equation(numbering: "(1)")
#show heading: set text(font: head_font, weight: "bold", fill: ink)

#block(sticky: true, below: 0.5em)[
  #text(font: head_font, size: 15pt, weight: "bold")[Typst, CeTZ, and `cetz-plot` Working Samples]
  #v(2pt)
  #text(size: 8.4pt, fill: muted)[Self-contained idioms verified by `typst compile` in automated tests.]
  #v(3pt)
  #line(length: 100%, stroke: 0.5pt + rule)
]

= 1. CeTZ named anchors, layers, projections, and curve gotchas

#figure(
  canvas(length: 1cm, {
    // Always import draw:* inside canvas or helper closures for unqualified primitives.
    import draw: *

    let node_box(pos, label, name, fill_col: white, border_col: ink) = content(
      pos,
      text(size: 8.2pt, weight: "bold")[#label],
      name: name,
      frame: "rect",
      padding: (x: 6pt, y: 4.5pt),
      fill: fill_col,
      stroke: 0.65pt + border_col,
    )

    node_box((0, 0), [Raw instance $G$], "src")
    node_box((4.4, 0), [Gadget reduction], "mid", fill_col: tint, border_col: accent)
    node_box((9.0, 0), [Ground state $H_"eff"$], "sink")
    // Orthogonal coordinate ("mid", "|-", (0, -1.55)) takes x from "mid" and y = -1.55.
    node_box(("mid", "|-", (0, -1.55)), [Sealed validator check], "val", fill_col: rgb("#fef3c7"), border_col: warm)

    // Use on-layer(-1, ...) so background grouping boxes never cover foreground strokes.
    on-layer(-1, {
      rect(
        (rel: (-0.45, -0.62), to: "mid.south-west"),
        (rel: (0.45, 0.55), to: "sink.north-east"),
        fill: rgb("#f8fafc"),
        stroke: (paint: rule, thickness: 0.55pt, dash: "dashed"),
        radius: 3pt,
      )
    })

    // Connect named anchors ("a.east" -> "b.west"), never fragile raw coordinates.
    // Prefer mark: (end: "straight") over raw ">" strings; use stroke dicts, not stroke().
    line("src.east", "mid.west", stroke: 0.8pt + ink, mark: (end: "straight"), name: "e1")
    content("e1.mid", text(size: 7.4pt, fill: muted)[parse], fill: white, frame: "rect", stroke: none, padding: 1.5pt)

    line("mid.east", "sink.west", stroke: 0.9pt + accent, mark: (end: "straight"), name: "e2")
    content((rel: (0, 0.28), to: "e2.mid"), text(size: 7.4pt, fill: accent)[preserve gap $Delta$])

    line("sink.south", ("sink.south", "|-", "val.east"), "val.east", stroke: 0.75pt + warm, mark: (end: "straight"))

    // GOTCHA 1 (bezier): first two args are START and END; control points come last!
    bezier(
      "val.west",
      "src.south",
      (rel: (-1.5, 0), to: "val.west"),
      (rel: (0, -1.0), to: "src.south"),
      stroke: (paint: muted, thickness: 0.7pt, dash: "dashed"),
      mark: (end: "straight"),
    )

    // GOTCHA 2 (arc) + sub-figure origin shift: first arg to arc() is the ARC START POINT,
    // not the circle center. Use set-origin() for local sub-diagrams.
    set-origin((11.7, -0.55))
    circle((0, 0), radius: 0.42, stroke: 0.5pt + rule, name: "ring")
    arc((0.62, 0), start: 0deg, delta: 135deg, radius: 0.62, stroke: 0.85pt + accent, mark: (end: "straight"))
    content((0, -0.82), text(size: 7.2pt, fill: muted)[phase rotation])
  }),
  caption: [Named-anchor diagram combining `on-layer`, `("a", "|-", b)`, `bezier(start, end, c1, c2)`, and `arc(start_pt, ...)`.],
)

= 2. CeTZ hierarchy and search tree (`tree.tree`)

#figure(
  canvas(length: 1cm, {
    import draw: *
    tree.tree(
      (
        [Target bound $epsilon lt.eq 10^(-5)$],
        ([Static screening], [20 ppm floor (conflict)]),
        (
          [Dynamical Casida modes],
          [Low-$n$ $F$ bias closed],
          [Isotope transfer $6.8 times 10^(-6)$],
        ),
      ),
      direction: "down",
      grow: 1.15,
      spread: 2.3,
      draw-node: (node, ..) => {
        let is_leaf = node.children.len() == 0
        content(
          (0, 0),
          text(size: 7.4pt, weight: if node.depth == 0 { "bold" } else { "regular" })[#node.content],
          frame: "rect",
          padding: (x: 5.5pt, y: 3.5pt),
          fill: if is_leaf { tint } else { white },
          stroke: 0.55pt + if is_leaf { accent } else { rule },
          name: "box",
        )
      },
      draw-edge: (from, to, ..) => line(
        from + ".box.south",
        to + ".box.north",
        stroke: 0.65pt + muted,
        mark: (end: "straight"),
      ),
    )
  }),
  caption: [Compact decision or subgoal tree rendered directly from nested tuples via `tree.tree`.],
)

= 3. `cetz-plot` scientific curves, bands, reference lines, and grouped bars

#figure(
  grid(
    columns: (1.05fr, 0.95fr),
    gutter: 10pt,
    align: top,
    canvas(length: 1cm, {
      import draw: *
      set-style(
        axes: (stroke: 0.55pt + muted, tick: (stroke: 0.5pt + muted, length: 0.08)),
        legend: (stroke: none, fill: rgb("#ffffffd9"), scale: 78%),
      )
      // GOTCHA 3 (`y-ticks`): pass `()` (empty array), NOT `none`, when `y-tick-step` is
      // numeric or `auto`.
      plot.plot(
        size: (6.3, 3.6),
        axis-style: "scientific-auto",
        x-tick-step: calc.pi / 2,
        x-format: plot.formats.multiple-of,
        y-min: -1.3,
        y-max: 1.5,
        y-tick-step: 0.5,
        y-ticks: (),
        x-label: text(size: 7.5pt)[Phase $theta$],
        y-label: text(size: 7.5pt)[Response $R(theta)$],
        legend: "inner-north-east",
        {
          let dom = (0, 1.5 * calc.pi)
          let exact(x) = calc.sin(x)
          let approx_lo(x) = calc.sin(x) - 0.18 * calc.cos(x / 2)
          let approx_hi(x) = calc.sin(x) + 0.18 * calc.cos(x / 2)

          // GOTCHA 4 (`add-vline`): add-vline sets y-domain to (none, none). Always add a
          // real series (or invisible 2-point domain anchor) before plot.annotate()!
          plot.add-fill-between(
            approx_lo,
            approx_hi,
            domain: dom,
            style: (fill: rgb("#dbeafe"), stroke: none),
            label: [$plus.minus 1 sigma$ band],
          )
          plot.add(exact, domain: dom, style: (stroke: 1.1pt + accent), label: [Theory])
          plot.add(
            ((0.4, 0.37), (1.2, 0.91), (2.1, 0.84), (3.1, 0.05), (4.1, -0.80)),
            mark: "o",
            mark-size: 0.12,
            mark-style: (fill: white, stroke: 0.85pt + warm),
            style: (stroke: none),
            label: [Measured],
          )
          plot.add-hline(0, style: (stroke: 0.45pt + rule))
          plot.add-vline(calc.pi, style: (stroke: (paint: warm, thickness: 0.7pt, dash: "dashed")))
          plot.annotate({
            content((calc.pi - 0.12, -0.95), text(size: 6.8pt, fill: warm)[node $theta = pi$], anchor: "east")
          })
        },
      )
    }),
    canvas(length: 1cm, {
      import draw: *
      set-style(
        axes: (stroke: 0.55pt + muted, tick: (stroke: 0.5pt + muted, length: 0.08)),
        legend: (stroke: none, fill: white, scale: 76%),
        barchart: (bar-width: 0.76, cluster-gap: 0.06),
      )
      let rows = (
        ([N=32], 1.8, 0.9, 0.42),
        ([N=64], 3.4, 1.5, 0.58),
        ([N=128], 6.9, 2.6, 0.79),
      )
      chart.barchart(
        mode: "clustered",
        size: (5.6, 3.6),
        label-key: 0,
        value-key: (..range(1, 4)),
        x-tick-step: 2.0,
        rows,
        labels: ([Baseline], [Static], [Dynamical]),
        legend: "inner-north-east",
      )
    }),
  ),
  caption: [Left: `plot.plot` with `add-fill-between`, discrete markers, `add-vline`, and `plot.annotate`. Right: clustered `chart.barchart`.],
)

= 4. Shape-checked paginating table, breakable callout, and physics math

// Keep long tables directly in page flow (never inside unbreakable figure/block wrappers)
// so `table.header(repeat: true)` repeats cleanly across page breaks.
#let checked_table(columns, headers, rows) = {
  assert(
    headers.len() == columns.len(),
    message: "checked_table: " + str(headers.len()) + " headers vs " + str(columns.len()) + " columns",
  )
  for (i, r) in rows.enumerate() {
    assert(
      r.len() == columns.len(),
      message: "checked_table: row " + str(i + 1) + " has " + str(r.len()) + " cells vs " + str(columns.len()),
    )
  }
  set par(justify: false)
  set text(size: 8.5pt)
  table(
    columns: columns,
    inset: (x: 5pt, y: 3.5pt),
    stroke: (_, y) => (bottom: if y == 0 { 0.7pt + accent } else { 0.4pt + rule }),
    fill: (_, y) => if y == 0 { tint } else { none },
    table.header(repeat: true, ..headers.map(h => text(font: head_font, weight: "bold", h))),
    ..rows.flatten(),
  )
}

#checked_table(
  (1.1fr, 1.8fr, auto),
  ([Idiom], [Typst expression], [Note]),
  (
    ([Bra-ket & operator], [$chevron.l phi | hat(H)_"eff" | psi chevron.r$], [Built-in math]),
    ([Piecewise cases], [$f(x) = cases(x^2 &"if" x gt.eq 0, 0 &"otherwise")$], [Aligned `&`]),
    ([Block matrix], [$mat(A, B; 0, bb(I)_n)$], [Semicolon rows]),
  ),
)

// Use block(breakable: true) for callouts and sticky headings so pages never clip long notes.
#block(
  width: 100%,
  breakable: true,
  fill: tint,
  stroke: (left: 2pt + accent),
  inset: (x: 8pt, y: 5.5pt),
  above: 0.6em,
)[
  #block(sticky: true, below: 2pt)[*Layout invariant.*]
  Keep body prose justified, table cells ragged-right (`set par(justify: false)`), long callouts `breakable: true`, and section headers `sticky: true`, exemplified by the resolvent identity
  $ G(omega) = (omega bb(I) - hat(H)_0 - hat(Sigma)(omega))^(-1). $
]
