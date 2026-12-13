// Autoresearch living campaign status report template.
// Copy to <project>/docs/status_report.typ on Cycle 1 and update in place after each cycle.
// Detailed single-run records stay in .worktrees/attempt-NNN/LOG.md; do not duplicate an
// all-attempts table here. When citing literature, copy .knowledge/references.bib to
// docs/references.bib and call `#bibliography("references.bib", ...)` so compilation
// stays inside docs/ without widening Typst `--root`. For non-Latin / CJK text, pass an
// installed CJK-capable font via `--input body-font="Noto Serif CJK SC"`.
//
// Compile:
//   typst compile docs/status_report.typ docs/status_report.pdf
// Headless / bundled-font build:
//   typst compile --ignore-system-fonts --input heading-font="Libertinus Serif" docs/status_report.typ docs/status_report.pdf

#import "@preview/cetz:0.4.2"
#import "@preview/cetz-plot:0.1.3": plot

// ==================== CAMPAIGN METADATA ====================
#let campaign_name = [TODO Campaign]
#let report_title = [TODO: First-principles solver or model goal in one concrete line]
#let cycle_label = [02]
#let attempt_label = [012]
#let report_date = [2026-12-13]

// ==================== TYPOGRAPHY & PALETTE ====================
#let input_font = sys.inputs.at("body-font", default: sys.inputs.at("heading-font", default: none))
#let font_stack = if input_font != none {
  (input_font, "Libertinus Serif")
} else {
  ("Helvetica Neue", "Helvetica", "Arial", "Libertinus Serif")
}

#let ink = rgb("#0f172a")
#let body_muted = rgb("#334155")
#let slate = rgb("#475569")
#let subtle = rgb("#64748b")
#let border_rule = rgb("#cbd5e1")
#let panel_bg = rgb("#f8fafc")
#let header_bg = rgb("#f1f5f9")
#let primary_blue = rgb("#1d4ed8")
#let deep_blue = rgb("#1e3a8a")
#let pass_green = rgb("#059669")
#let gap_red = rgb("#dc2626")

#set document(title: report_title)
#set page(
  paper: "us-letter",
  margin: (top: 0.42in, bottom: 0.44in, left: 0.50in, right: 0.50in),
  footer: context [
    #set text(font: font_stack, size: 7.2pt, fill: subtle)
    #line(length: 100%, stroke: 0.4pt + border_rule)
    #v(1.5pt)
    #grid(
      columns: (1fr, auto, 1fr),
      align: (left, center, right),
      [#campaign_name Autoresearch Status Report],
      [Cycle #cycle_label, Attempt #attempt_label, #report_date],
      [Page #counter(page).display("1 / 1", both: true)],
    )
  ],
)

#set text(font: font_stack, size: 8.3pt, fill: ink)
#set super(typographic: false, size: 0.68em, baseline: -0.35em)
#set sub(typographic: false, size: 0.68em, baseline: 0.18em)
#set par(justify: true, leading: 0.48em, spacing: 0.55em)
#set list(indent: 0.8em, body-indent: 0.4em, spacing: 0.32em)
#set heading(numbering: "1.")

#show heading.where(level: 1): it => block(sticky: true, above: 0.72em, below: 0.42em)[
  #text(size: 9.8pt, weight: "bold", fill: ink)[#it]
  #v(-0.42em)
  #line(length: 100%, stroke: 0.7pt + primary_blue)
]

#show heading.where(level: 2): it => block(sticky: true, above: 0.48em, below: 0.22em)[
  #text(size: 8.6pt, weight: "bold", fill: deep_blue)[#it.body]
]

// ==================== REUSABLE COMPONENTS ====================
#let badge(label, bg, fg, border: none) = box(
  fill: bg,
  stroke: border,
  inset: (x: 4pt, y: 1.4pt),
  radius: 2pt,
  baseline: 0.1em,
  text(size: 6.8pt, weight: "bold", fill: fg)[#label],
)

#let pass-badge = badge("PASS", rgb("#dcfce7"), rgb("#166534"))
#let new-pass-badge = badge("NEW PASS", rgb("#dbeafe"), primary_blue, border: 0.45pt + primary_blue)
#let fail-badge = badge("GAP", rgb("#fee2e2"), rgb("#991b1b"))
#let new-badge = badge("NEW", rgb("#dbeafe"), primary_blue)
#let updated-badge = badge("UPDATED", rgb("#fef3c7"), rgb("#92400e"))
#let rec-badge = badge("RECOMMENDED", primary_blue, white)
#let off-goal-badge = badge("OFF-GOAL", rgb("#f1f5f9"), slate)

// Unified opening: plain title, one quiet metadata line, and two concise prose
// paragraphs covering the whole project and what this round accomplished.
// No dashboard numbers strip and no separate repeated motivation section.
#let report_opening(
  title: report_title,
  meta: [],
  project: [],
  round: [],
) = {
  block(breakable: false, below: 0.45em)[
    #text(size: 14.5pt, weight: "bold", fill: ink)[#title]
    #v(1.8pt)
    #text(size: 7.8pt, fill: slate)[#meta]
    #v(2.5pt)
    #line(length: 100%, stroke: 0.5pt + border_rule)
  ]
  block(
    width: 100%,
    breakable: true,
    fill: panel_bg,
    stroke: (left: 2.5pt + primary_blue, rest: 0.45pt + border_rule),
    inset: (x: 8.5pt, y: 6pt),
    radius: 2pt,
    below: 0.55em,
  )[
    *The project.* #project

    *This round.* #round
  ]
}

// Architecture module block. Pass state: "new" or "updated" for modules added or
// modified in the latest cycle; clear back to `none` on subsequent cycles.
#let arch_module(title, state: none, body) = {
  assert(
    state in (none, "new", "updated"),
    message: "arch_module: state must be none, \"new\", or \"updated\", got " + repr(state),
  )
  block(width: 100%, breakable: true, below: 0.45em)[
    #block(sticky: true, below: 0.2em)[
      #text(size: 8.6pt, weight: "bold", fill: deep_blue)[#title]
      #if state == "new" [ #h(3pt) #new-badge ]
      #if state == "updated" [ #h(3pt) #updated-badge ]
    ]
    #body
  ]
}

// Paginating validation gate scorecard. Fails loudly with the row index if a row's
// cell count disagrees with `columns`. Keep outside unbreakable boxes.
#let gate_table(
  rows,
  columns: (2.35fr, 1.32fr, 1.45fr, 1.15fr, 0.78fr),
  headers: ([Validation gate], [Acceptance bar], [Current best], [Baseline / prior], [Status]),
  new_rows: (),
) = {
  assert(
    headers.len() == columns.len(),
    message: "gate_table: " + str(headers.len()) + " headers but " + str(columns.len()) + " columns",
  )
  for (i, row) in rows.enumerate() {
    assert(
      row.len() == columns.len(),
      message: "gate_table: row " + str(i + 1) + " has " + str(row.len()) + " cells but the table has " + str(columns.len()) + " columns",
    )
  }
  set text(size: 7.7pt)
  set par(justify: false, leading: 0.42em)
  table(
    columns: columns,
    inset: (x: 4.5pt, y: 2.4pt),
    stroke: (x: none, y: 0.35pt + border_rule),
    fill: (_, row) => if row == 0 {
      header_bg
    } else if (row - 1) in new_rows {
      rgb("#eff6ff")
    } else if calc.odd(row) {
      white
    } else {
      panel_bg
    },
    align: (col, _) => if col == 0 { left + horizon } else if col == columns.len() - 1 { center + horizon } else { right + horizon },
    table.header(repeat: true, ..headers.map(h => text(weight: "bold", size: 7.7pt, h))),
    ..rows.flatten(),
  )
}

// Root-cause lesson item. Keep cumulative confirmed lessons concise across cycles;
// mark lessons added in the latest cycle with `is_new: true`.
#let lesson_item(title, is_new: false, off_goal: false, confidence: "confirmed", body) = {
  assert(
    confidence in ("confirmed", "suspected"),
    message: "lesson_item: confidence must be \"confirmed\" or \"suspected\", got " + repr(confidence),
  )
  block(
    width: 100%,
    breakable: true,
    inset: (left: 6pt, y: 1.5pt),
    stroke: (left: 1.8pt + if is_new { primary_blue } else { border_rule }),
    below: 0.38em,
  )[
    #text(weight: "bold", fill: ink)[#title]
    #if is_new [ #h(3pt) #new-badge ]
    #if off_goal [ #h(3pt) #off-goal-badge ]
    #h(3pt) #text(size: 7.2pt, fill: subtle)[(#confidence)]
    #v(1pt)
    #body
  ]
}

// Cumulative dead-end entry so later cycles never retry a falsified approach.
#let blacklist_item(is_new: false, body) = block(
  width: 100%,
  breakable: true,
  below: 0.25em,
)[
  #text(fill: gap_red, weight: "bold")[×] #if is_new [#new-badge #h(2pt)] #body
]

// Next-round direction / localized gap card.
#let gap_card(
  title,
  recommended: false,
  fill_color: rgb("#eff6ff"),
  border_color: rgb("#3b82f6"),
  title_color: rgb("#1e40af"),
  body,
) = block(
  width: 100%,
  breakable: true,
  fill: fill_color,
  stroke: 0.6pt + border_color,
  inset: 6pt,
  radius: 2.5pt,
)[
  #block(sticky: true, below: 2pt)[
    #text(weight: "bold", fill: title_color, size: 8.3pt)[#title]
    #if recommended [ #h(3pt) #rec-badge ]
  ]
  #body
]

// Two-panel CeTZ-plot campaign figure:
// (a) Primary score across all scored attempts, with prior cycles muted and the latest
//     cycle highlighted in blue against the target bar. Automatically falls back to
//     linear scale if scores or bar include zero or negative values, and renders an
//     explicit empty state when no attempt has produced a numeric score yet.
// (b) Normalized gate ratios (<= 1.0 passes; `value / target` for direction: "min",
//     `target / value` for direction: "max", or `passed: bool` for Boolean guards) on a
//     log10 horizontal scale, validating gate states and selecting up to `max_gates`
//     (prioritizing gaps and newly passed gates) so labels never collide.
#let campaign_plots(
  prior_attempts: (),
  new_attempts: (),
  bar: 1.0,
  bar_label: [Goal = 1.0],
  y_mode: "log",
  y_label: [Composite score (log)],
  left_title: [(a) Campaign convergence],
  milestones: (),
  gates: (),
  max_gates: 16,
  x_exp_range: (-4, 2),
  right_title: [(b) Gate ratios vs target],
  baseline_name: [Baseline],
) = {
  assert(
    y_mode in ("log", "linear"),
    message: "campaign_plots: y_mode must be \"log\" or \"linear\", got " + repr(y_mode),
  )
  assert(
    x_exp_range.len() == 2 and x_exp_range.at(1) - x_exp_range.at(0) >= 1,
    message: "campaign_plots: x_exp_range must be (min_exp, max_exp) with max_exp >= min_exp + 1",
  )
  assert(max_gates >= 1, message: "campaign_plots: max_gates must be >= 1")
  for (mi, m) in milestones.enumerate() {
    assert(
      m.len() == 3 or m.len() == 5,
      message: "campaign_plots: milestone " + str(mi + 1) + " must be (x, y, label) or (x, y, anchor, dy, label)",
    )
  }

  let (rx_min, rx_max) = x_exp_range
  let rx_tick_step = if rx_max - rx_min >= 2 { 2 } else { 1 }
  let rx_ticks = range(rx_min, rx_max + 1)
    .filter(k => calc.rem(k - rx_min, rx_tick_step) == 0)
    .map(k => (k, text(size: 6.8pt)[$10^#k$]))

  // Normalize and validate every gate up front.
  let normalized_gates = gates.enumerate().map(((gi, g)) => {
    assert(
      "state" in g and g.state in ("pass", "new-pass", "gap"),
      message: "campaign_plots: gate " + str(gi + 1) + " must set state to \"pass\", \"new-pass\", or \"gap\"",
    )
    let st = g.state
    let dir = g.at("direction", default: "min")
    assert(
      dir in ("min", "max"),
      message: "campaign_plots: gate " + str(gi + 1) + " direction must be \"min\" or \"max\"",
    )
    let inclusive = g.at("inclusive", default: true)
    let is_bool = ("passed" in g) and ("ratio" not in g) and ("value" not in g)
    let norm_ratio = if is_bool {
      assert(type(g.passed) == bool, message: "campaign_plots: gate passed must be bool")
      if g.passed { calc.pow(10.0, rx_min + 0.45) } else { calc.pow(10.0, rx_max - 0.35) }
    } else if "value" in g and "target" in g {
      let val = g.value
      let tgt = g.target
      if dir == "min" {
        if tgt > 0 {
          val / tgt
        } else if tgt == 0 {
          if val < 0 or (inclusive and val == 0) { 0.0 } else { calc.pow(10.0, rx_max + 1) }
        } else {
          assert(false, message: "campaign_plots: negative target requires pre-normalized ratio")
        }
      } else {
        if tgt > 0 {
          if val > 0 { tgt / val } else { calc.pow(10.0, rx_max + 1) }
        } else if tgt == 0 {
          if val > 0 or (inclusive and val == 0) { 0.0 } else { calc.pow(10.0, rx_max + 1) }
        } else {
          assert(false, message: "campaign_plots: negative target requires pre-normalized ratio")
        }
      }
    } else {
      assert("ratio" in g, message: "campaign_plots: gate " + str(gi + 1) + " needs ratio, (value, target), or passed")
      let raw_r = g.ratio
      assert(raw_r >= 0, message: "campaign_plots: gate " + str(gi + 1) + " ratio must be >= 0")
      if dir == "max" {
        if raw_r > 0 { 1.0 / raw_r } else { calc.pow(10.0, rx_max + 1) }
      } else {
        raw_r
      }
    }

    let passes = if is_bool {
      g.passed
    } else if inclusive {
      norm_ratio <= 1.0 + 1e-12
    } else {
      norm_ratio < 1.0 - 1e-12
    }
    if not g.at("allow_override", default: false) {
      if st in ("pass", "new-pass") {
        assert(
          passes,
          message: "campaign_plots: gate " + str(gi + 1) + " has passing state \"" + st + "\" but normalized ratio exceeds the acceptance bar",
        )
      } else {
        assert(
          not passes,
          message: "campaign_plots: gate " + str(gi + 1) + " has state \"gap\" but normalized ratio meets the acceptance bar",
        )
      }
    }

    let base_raw = if "baseline_value" in g and "target" in g and g.target > 0 {
      if dir == "min" {
        g.baseline_value / g.target
      } else if g.baseline_value > 0 {
        g.target / g.baseline_value
      } else {
        calc.pow(10.0, rx_max + 1)
      }
    } else {
      let br = g.at("baseline_ratio", default: none)
      if br == none {
        none
      } else if dir == "max" {
        if br > 0 { 1.0 / br } else { calc.pow(10.0, rx_max + 1) }
      } else {
        br
      }
    }
    let val_lbl = g.at("value_label", default: if is_bool { if g.passed [PASS] else [GAP] } else [])
    (
      label: g.label,
      state: st,
      norm_ratio: norm_ratio,
      base_ratio: base_raw,
      value_label: val_lbl,
    )
  })

  // Select up to max_gates when the scorecard is very long, keeping all gaps and new passes first.
  let shown_gates = if normalized_gates.len() <= max_gates {
    normalized_gates
  } else {
    let urgent = normalized_gates.filter(g => g.state in ("gap", "new-pass"))
    let rest = normalized_gates
      .filter(g => g.state == "pass")
      .sorted(key: g => -g.norm_ratio)
    (urgent + rest).slice(0, max_gates)
  }
  let ngates = shown_gates.len()
  let right_h = if ngates <= 8 { 3.35 } else { calc.min(6.2, 3.35 + (ngates - 8) * 0.34) }
  let gate_yticks = shown_gates.enumerate().map(((i, g)) => {
    let st = g.state
    let wt = if st == "pass" { "regular" } else { "bold" }
    let col = if st == "gap" { rgb("#991b1b") } else if st == "new-pass" { deep_blue } else { ink }
    (ngates - 1 - i, text(size: 6.6pt, weight: wt, fill: col)[#g.label])
  })

  let all_pts = prior_attempts + new_attempts
  let has_scores = all_pts.len() > 0
  let raw_y_candidates = (
    all_pts.map(p => p.at(1))
    + (if bar != none { (bar,) } else { () })
    + milestones.map(m => m.at(1))
  )
  let eff_y_mode = if y_mode == "log" and raw_y_candidates.any(v => v <= 0) {
    "linear"
  } else {
    y_mode
  }
  let eff_y_label = if eff_y_mode != y_mode and y_label == [Composite score (log)] {
    [Primary score]
  } else {
    y_label
  }
  let map_y(v) = if eff_y_mode == "log" { calc.log(v, base: 10) } else { v }

  block(width: 100%, breakable: false, above: 0.3em, below: 0.2em)[
    #set par(justify: false)
    #grid(
      columns: (0.94fr, 1.26fr),
      gutter: 8pt,
      align: top,
      [
        #text(size: 7.8pt, weight: "bold", fill: ink)[#left_title]
        #v(2pt)
        #if not has_scores [
          #block(
            width: 100%,
            height: 3.35cm,
            fill: panel_bg,
            stroke: 0.45pt + border_rule,
            radius: 2pt,
            inset: 8pt,
          )[
            #align(center + horizon)[
              #text(size: 7.4pt, fill: slate)[No scored attempts yet; rejected or crashed runs stay in single-run `LOG.md` files.]
            ]
          ]
        ] else [
          #{
            let mapped_prior = prior_attempts.map(((x, y)) => (x, map_y(y)))
            let mapped_new = new_attempts.map(((x, y)) => (x, map_y(y)))
            let bridge = if mapped_prior.len() > 0 and mapped_new.len() > 0 {
              (mapped_prior.last(),) + mapped_new
            } else {
              mapped_new
            }
            let xs = all_pts.map(p => p.at(0))
            let ys = all_pts.map(p => map_y(p.at(1))) + (if bar != none { (map_y(bar),) } else { () })
            let xmin = calc.min(..xs) - 0.6
            let xmax = calc.max(..xs) + 0.8
            let raw_ymin = calc.min(..ys)
            let raw_ymax = calc.max(..ys)
            let lin_span = if raw_ymax > raw_ymin {
              raw_ymax - raw_ymin
            } else {
              calc.max(1.0, calc.abs(raw_ymax) * 0.2)
            }
            let ymin = if eff_y_mode == "log" {
              calc.floor(raw_ymin - 0.35)
            } else {
              raw_ymin - lin_span * 0.14
            }
            let ymax = if eff_y_mode == "log" {
              let hi = calc.ceil(raw_ymax + 0.62)
              if hi <= ymin { ymin + 1 } else { hi }
            } else {
              raw_ymax + lin_span * 0.22
            }
            let ystep = if eff_y_mode == "log" {
              let yspan = ymax - ymin
              if yspan > 10 { calc.ceil(yspan / 5) } else if yspan > 5 { 2 } else { 1 }
            } else {
              auto
            }
            let yticks = if eff_y_mode == "log" {
              range(int(ymin), int(ymax) + 1)
                .filter(k => calc.rem(k - int(ymin), ystep) == 0)
                .map(k => (k, text(size: 6.8pt)[$10^#k$]))
            } else {
              ()
            }
            let xspan = calc.max(1.0, calc.max(..xs) - calc.min(..xs))
            let raw_xstep = calc.max(1.0, calc.ceil(xspan / 6.0))
            let xmag = calc.pow(10.0, calc.floor(calc.log(raw_xstep, base: 10)))
            let xnorm = raw_xstep / xmag
            let xnice = if xnorm <= 1 { 1 } else if xnorm <= 2 { 2 } else if xnorm <= 5 { 5 } else { 10 }
            let xstep = calc.max(1, int(calc.round(xnice * xmag)))

            cetz.canvas(length: 1cm, {
              import cetz.draw: *
              set-style(axes: (
                stroke: 0.55pt + slate,
                tick: (stroke: 0.5pt + slate, length: 0.08),
              ))
              plot.plot(
                size: (5.6, right_h),
                axis-style: "scientific-auto",
                x-min: xmin,
                x-max: xmax,
                y-min: ymin,
                y-max: ymax,
                x-tick-step: xstep,
                x-format: v => text(size: 6.8pt)[#int(calc.round(v))],
                y-tick-step: if eff_y_mode == "log" { none } else { auto },
                y-ticks: yticks,
                x-label: text(size: 7.1pt)[Scored attempt],
                y-label: text(size: 7.1pt)[#eff_y_label],
                {
                  if bar != none {
                    let by = map_y(bar)
                    plot.add-hline(
                      by,
                      style: (stroke: (paint: pass_green, thickness: 0.85pt, dash: "dashed")),
                    )
                    plot.annotate({
                      content(
                        (xmin + 0.25, by - (ymax - ymin) * 0.03),
                        box(fill: rgb("#ffffffd9"), inset: (x: 1.5pt, y: 0.5pt), text(size: 6.4pt, weight: "bold", fill: pass_green)[#bar_label]),
                        anchor: "north-west",
                      )
                    })
                  }
                  if mapped_prior.len() > 0 {
                    plot.add(
                      mapped_prior,
                      mark: "o",
                      mark-size: 0.11,
                      mark-style: (fill: white, stroke: 0.85pt + subtle),
                      style: (stroke: 0.9pt + subtle),
                    )
                  }
                  if bridge.len() > 0 {
                    plot.add(
                      bridge,
                      style: (stroke: 1.35pt + primary_blue),
                    )
                  }
                  if mapped_new.len() > 0 {
                    plot.add(
                      mapped_new,
                      mark: "o",
                      mark-size: 0.145,
                      mark-style: (fill: primary_blue, stroke: 0.8pt + deep_blue),
                      style: (stroke: none),
                    )
                  }
                  for m in milestones {
                    let mx = m.at(0)
                    let my = map_y(m.at(1))
                    let anchor_pos = if m.len() == 5 { m.at(2) } else { "south-west" }
                    let dy = if m.len() == 5 { m.at(3) } else { (ymax - ymin) * 0.08 }
                    let mlabel = if m.len() == 5 { m.at(4) } else { m.at(2) }
                    plot.annotate({
                      content(
                        (mx, my + dy),
                        box(fill: rgb("#ffffffcc"), inset: (x: 1.2pt, y: 0.6pt), text(size: 6.2pt, fill: ink)[#mlabel]),
                        anchor: anchor_pos,
                      )
                    })
                  }
                },
              )
            })
          }
        ]
      ],
      [
        #text(size: 7.8pt, weight: "bold", fill: ink)[#right_title]
        #v(2pt)
        #if ngates == 0 [
          #block(
            width: 100%,
            height: 3.35cm,
            fill: panel_bg,
            stroke: 0.45pt + border_rule,
            radius: 2pt,
            inset: 8pt,
          )[
            #align(center + horizon)[
              #text(size: 7.4pt, fill: slate)[No quantitative gate ratios plotted; see the validation scorecard table below.]
            ]
          ]
        ] else [
          #cetz.canvas(length: 1cm, {
            import cetz.draw: *
            set-style(axes: (
              stroke: 0.55pt + slate,
              tick: (stroke: 0.5pt + slate, length: 0.08),
            ))
            plot.plot(
              size: (5.8, right_h),
              axis-style: "scientific-auto",
              x-min: rx_min,
              x-max: rx_max,
              y-min: -0.65,
              y-max: ngates - 0.35,
              x-tick-step: none,
              x-ticks: rx_ticks,
              y-tick-step: none,
              y-ticks: gate_yticks,
              x-label: text(size: 7.1pt)[Normalized gate ratio ($lt.eq 1.0$ passes)],
              y-label: none,
              {
                plot.add(
                  ((rx_min, 0), (rx_min, calc.max(0, ngates - 1))),
                  style: (stroke: none),
                )
                if rx_min <= 0 and rx_max >= 0 {
                  plot.add-vline(
                    0,
                    style: (stroke: (paint: ink, thickness: 0.8pt, dash: "dashed")),
                  )
                }
                for (i, g) in shown_gates.enumerate() {
                  let y = ngates - 1 - i
                  let raw_lx = if g.norm_ratio <= 0 {
                    rx_min - 0.1
                  } else {
                    calc.log(g.norm_ratio, base: 10)
                  }
                  let clamped_low = raw_lx < rx_min + 0.14
                  let clamped_high = raw_lx > rx_max - 0.06
                  let lx = calc.clamp(raw_lx, rx_min + 0.14, rx_max - 0.06)
                  let st = g.state
                  let fill_col = if st == "gap" {
                    gap_red
                  } else if st == "new-pass" {
                    primary_blue
                  } else {
                    rgb("#10b981")
                  }
                  let bound_prefix = if clamped_low and g.norm_ratio == 0 [] else if clamped_low [<] else if clamped_high [>] else []
                  let tag = if st == "new-pass" {
                    [#bound_prefix#g.value_label *NEW*]
                  } else {
                    [#bound_prefix#g.value_label]
                  }
                  let base_r = g.base_ratio
                  let bx_raw = if base_r == none {
                    none
                  } else if base_r <= 0 {
                    rx_min + 0.08
                  } else {
                    calc.log(base_r, base: 10)
                  }
                  let bx = if bx_raw == none {
                    none
                  } else {
                    calc.clamp(bx_raw, rx_min + 0.08, rx_max - 0.06)
                  }
                  let bx_clipped = bx_raw != none and bx_raw > rx_max - 0.06
                  let inside_bar = (st != "gap") and (lx - rx_min >= 1.45)
                  let label_x = if inside_bar {
                    lx - 0.10
                  } else if bx != none and bx >= lx and bx - lx < 0.75 {
                    bx + 0.16
                  } else {
                    lx + 0.10
                  }
                  plot.annotate({
                    rect(
                      (rx_min, y - 0.27),
                      (lx, y + 0.27),
                      fill: fill_col,
                      stroke: if st == "new-pass" { 0.55pt + deep_blue } else { none },
                    )
                    if bx != none {
                      if bx_clipped {
                        line(
                          (bx - 0.08, y + 0.15),
                          (bx + 0.05, y),
                          (bx - 0.08, y - 0.15),
                          close: true,
                          fill: white,
                          stroke: 0.65pt + ink,
                        )
                      } else {
                        line(
                          (bx - 0.09, y),
                          (bx, y + 0.17),
                          (bx + 0.09, y),
                          (bx, y - 0.17),
                          close: true,
                          fill: ink,
                          stroke: 0.45pt + white,
                        )
                      }
                    }
                    if inside_bar or lx > rx_max - 0.95 {
                      content(
                        (lx - 0.10, y),
                        text(size: 6.1pt, weight: "bold", fill: white)[#tag],
                        anchor: "east",
                      )
                    } else {
                      content(
                        (label_x, y),
                        box(
                          fill: rgb("#ffffffcc"),
                          inset: (x: 1pt, y: 0.3pt),
                          text(size: 6.2pt, weight: if st == "pass" { "regular" } else { "bold" }, fill: ink)[#tag],
                        ),
                        anchor: "west",
                      )
                    }
                  })
                }
              },
            )
          })
          #if normalized_gates.len() > shown_gates.len() [
            #v(1pt)
            #text(size: 6.6pt, fill: slate)[
              Showing #shown_gates.len() of #normalized_gates.len() gates (all remaining gaps and newly passed gates first; complete list in scorecard below).
            ]
          ]
        ]
      ],
    )
    #v(1pt)
    #text(size: 7.0pt, fill: slate)[
      #box(circle(radius: 2.1pt, stroke: 0.8pt + subtle, fill: white), baseline: 0.5pt) Prior cycles
      #h(7pt)
      #box(circle(radius: 2.3pt, stroke: 0.8pt + deep_blue, fill: primary_blue), baseline: 0.5pt) Latest cycle (NEW)
      #if ngates > 0 [
        #h(7pt)
        #box(rect(width: 7pt, height: 4.5pt, fill: rgb("#10b981")), baseline: 0.5pt) Pass
        #h(7pt)
        #box(rect(width: 7pt, height: 4.5pt, fill: primary_blue, stroke: 0.45pt + deep_blue), baseline: 0.5pt) Newly passed this cycle
        #h(7pt)
        #box(rect(width: 7pt, height: 4.5pt, fill: gap_red), baseline: 0.5pt) Remaining gap
        #if baseline_name != none [
          #h(7pt) ◆ #baseline_name
        ]
      ]
    ]
  ]
}

// ==================== EXAMPLE REPORT BODY (REPLACE PER CAMPAIGN) ====================

#report_opening(
  title: report_title,
  meta: [Cycle #cycle_label · Attempts 007 to 012 · #report_date · Runtime 118 s of 300 s limit · Sealed holdout 0 / 1 spent],
  project: [
    TODO: State the whole project in three to four plain sentences: what problem we are solving, why standard baselines break down quantitatively, what single candidate this campaign builds under `time_limit_seconds`, and what the `GOAL.md` acceptance bar requires on the sealed holdout. Every threshold in the gate table below traces to this bar.
  ],
  round: [
    TODO: Summarize this round in three to four sentences with honest denominators: Cycle 02 ran 6 approved attempts isolating two coupled screening uncertainties, 4 of 6 improved the primary score from `18.6` down to `2.41` (`1.4e4` at Attempt 001), and passing gates rose from 4 of 8 to 6 of 8 after screened ladder response closed isotope transfer and response $chi^2_"red"$. Two localized gaps remain on unseen high-$l$ states (`2.28e-5` vs `1e-5`) and coupled-series $chi^2_"red"$ (`3.62` vs `1.50`), with 0 authorized attempts remaining at this soft gate.
  ],
)

= Technical architecture of the current best candidate

TODO: Summarize how the current best candidate partitions the problem in one or two sentences, then detail each active module in the two-column grid below. Mark modules introduced in the latest cycle with `state: "new"` and modified modules with `state: "updated"`; clear prior-cycle tags to `none` on the next cycle.

#grid(
  columns: (1fr, 1fr),
  gutter: 8pt,
  [
    #arch_module([Core discretization and boundary matching], state: none)[
      TODO: Describe the representation, basis, or invariant that anchors the solver, including the key governing equation such as $R(E) = 1/2 sum_k |phi_k (r_0)|^2 / (E_k - E)$.
    ]

    #arch_module([Exact response and conservation guards], state: "updated")[
      TODO: Describe what changed in this module during the latest cycle and which guard or residual it tightened.
    ]
  ],
  [
    #arch_module([Screened correlation self-energy solver], state: "new")[
      TODO: Describe the newly introduced mechanism in the latest cycle, its asymptotic complexity, and the governing operator:
      $ hat(Sigma)(E) = hat(Sigma)^((2))_"screened" (E) + hat(Sigma)^((3))_"ladder" (E). $
    ]

    #arch_module([Coupled-channel reduction], state: none)[
      TODO: Describe how coupled channels, constraints, or multi-scale blocks are reduced without empirical overfitting.
    ]
  ],
)

= Campaign trajectory, validation scorecard, and cumulative lessons

#campaign_plots(
  prior_attempts: ((1, 1.4e4), (2, 3.2e3), (4, 210.0), (6, 18.6)),
  new_attempts: ((7, 9.4), (9, 4.1), (11, 2.8), (12, 2.41)),
  bar: 1.0,
  bar_label: [Goal = 1.0],
  left_title: [(a) Score descent across Cycles 01 to 02],
  milestones: (
    (1.45, 1.4e4, "west", 0.05, [001: 1.4e4]),
    (6.25, 18.6, "south-west", 0.42, [006: 18.6]),
    (11.8, 2.41, "south-east", 0.55, [012: 2.41]),
  ),
  gates: (
    (label: [Exact operator limit], ratio: 0.018, state: "pass", baseline_ratio: 45.0, value_label: [0.02x]),
    (label: [Conservation sum rule], ratio: 0.004, state: "pass", baseline_ratio: none, value_label: [4e-3x]),
    (label: [Causality probe], ratio: 0.12, state: "pass", baseline_ratio: none, value_label: [0.12x]),
    (label: [Extrapolation p95], ratio: 0.41, state: "pass", baseline_ratio: 3.2, value_label: [0.41x]),
    (label: [Isotope transfer], ratio: 0.68, state: "new-pass", baseline_ratio: 8.5, value_label: [0.68x]),
    (label: [Response chi-square], ratio: 0.82, state: "new-pass", baseline_ratio: 24.0, value_label: [0.82x]),
    (label: [Unseen high-l p95], ratio: 2.28, state: "gap", baseline_ratio: 5.4, value_label: [2.28x]),
    (label: [Coupled-series chi-sq], ratio: 2.41, state: "gap", baseline_ratio: 1.9, value_label: [2.41x]),
  ),
  right_title: [(b) Attempt 012 gate status (6 of 8 pass)],
  baseline_name: [Reference toolkit],
)
#text(size: 7.3pt, fill: slate)[
  *Figure 1.* Left: log-scale primary score across all scored attempts (`score = max_k (metric_k / limit_k)`, lower is better), with Cycle 01 in slate and Cycle 02 highlighted in blue against the `1.0` bar. Right: Attempt 012 normalized gate ratios, highlighting the two gates newly passed in Cycle 02.
]

#v(3pt)
#gate_table(
  new_rows: (4, 5),
  (
    ([Exact operator limit], [$lt.eq 1.0 times 10^(-9)$], [`1.80e-11`], [`4.50e-8`], pass-badge),
    ([Conservation sum rule], [$lt.eq 1.0 times 10^(-8)$], [`4.00e-11`], [n/a], pass-badge),
    ([Causality probe], [pass / $lt.eq 10^(-6)$], [`1.20e-7`], [n/a], pass-badge),
    ([Extrapolation p95], [$lt.eq 1.0 times 10^(-5)$], [`4.10e-6`], [`3.20e-5`], pass-badge),
    ([Isotope transfer p95], [$lt.eq 1.0 times 10^(-5)$], [`6.80e-6`], [`8.50e-5`], new-pass-badge),
    ([Response $chi^2_"red"$], [$lt.eq 1.50$], [`1.23`], [`36.0`], new-pass-badge),
    ([*Unseen high-$l$ p95*], [$lt.eq 1.0 times 10^(-5)$], [*`2.28e-5`*], [`5.40e-5`], fail-badge),
    ([*Coupled-series $chi^2_"red"$*], [$lt.eq 1.50$], [*`3.62`*], [`2.85`], fail-badge),
  ),
)

#v(3pt)
== Cumulative root-cause lessons, literature checks, and dead-end blacklist

#lesson_item([Screened ladder response closed isotope transfer and response chi-square], is_new: true, confidence: "confirmed")[
  *Observation.* Attempts 009 through 012 cut response $chi^2_"red"$ from `4.9` to `1.23` and isotope p95 from `2.1e-5` to `6.8e-6`.
  *Root cause.* Unscreened bare exchange overestimated core dipole shielding by `0.8%` across all transitions.
  *Evidence.* Validator reports on `.worktrees/attempt-009/LOG.md` through `attempt-012/LOG.md`.
  *Implication.* Promote screened ladder response to `## Selected` in `research/INSIGHTS.md`; freeze core dipole block.
]

#lesson_item([Boundary R-matrix continuity eliminated high-n box crowding], is_new: false, confidence: "confirmed")[
  *Observation.* Cycle 01 Attempt 004 cut high-$n$ operator error from `9.6e-3` to `1.8e-11`.
  *Root cause.* Matching interior Lobatto modes to analytic exterior decay avoids finite-box truncation.
  *Evidence.* Cycle 01 validator guard report (`attempt-004/report.json`).
  *Implication.* Retained as the permanent radial solver backbone.
]

*TODO and literature checks completed before ranking next round.* Checked `.knowledge/` and surveyed dynamical multipole screening and multichannel core polarization: added two candidate references to `research/INSIGHTS.md` under `## Candidate`, confirming static $omega = 0$ quadrupole rescaling hits a structural `20 ppm` floor while mode-resolved dynamical resolvents remain untested.

#blacklist_item(is_new: true)[Global scalar multipole rescaling on $k gt.eq 2$ exchange: distorts short-range core screening and regresses fine structure (`attempt-010/LOG.md`).]
#blacklist_item(is_new: false)[Unconstrained rational poles above the training energy window: causes wild extrapolation blowups (`attempt-006/LOG.md`).]

= Closing remaining gaps and ranked next-round directions

TODO: State remaining authorized attempts (`0` remaining at a soft gate), whether any holdout evaluation was spent (`0 / 1`), and present the top 2 to 4 directions filtered from 4 to 6 distinct candidates. Put `recommended: true` on the top choice.

#grid(
  columns: (1fr, 1fr),
  gutter: 7pt,
  [
    #gap_card(
      [Direction 1: Mode-resolved dynamical resolvents for high-$l$ (`2.28e-5` vs `1e-5`)],
      recommended: true,
      fill_color: rgb("#eff6ff"),
      border_color: rgb("#3b82f6"),
      title_color: rgb("#1e40af"),
    )[
      *Hypothesis and mechanism.* Replace static Unsöld denominators in $hat(Sigma)^((3))$ with spectral Casida eigenmodes $(Omega_nu, V_nu)$ to remove the `+45 ppm` low-$n$ $F$-state repulsion bias.

      *Why promising.* Attempt 012 residuals concentrate in low-$n$ states where valence energy $E_v$ sits comparable to outer core excitations, matching the static-screening breakdown found in the literature check. Fixing that bias closes the entire `2.3x` high-$l$ gap without adding empirical parameters.

      *Relation to prior attempts.* Rejects the blacklisted scalar `(f_k)` rescaling of Attempt 010 and builds directly on Attempt 012's cached Casida operators.

      *First discriminating attempt & signal.* Attempt 013 (`improve` on 012): keep if unseen high-$l$ p95 drops below `1.0e-5` within `180 s`; kill if p95 stays above `1.8e-5`.
    ]
  ],
  [
    #gap_card(
      [Direction 2: Regularized LS-jj coupled-channel fit (`3.62` vs `1.50`)],
      recommended: false,
      fill_color: rgb("#fffbeb"),
      border_color: rgb("#f59e0b"),
      title_color: rgb("#92400e"),
    )[
      *Hypothesis and mechanism.* Replace legacy heuristic channel priors with exact $L S$-to-$j j$ frame-transformation regularization and a `1.5e-5` defect floor on noisy two-photon training lines.

      *Why promising.* Per-series decomposition in Attempt 012 shows `88%` of coupled-series $chi^2$ comes from overfitting eight `1982` levels at nominal `1e-3` uncertainty, pushing error into odd-$n$ extrapolation. Regularizing against exact frame symmetry prevents that interpolation spike and targets $chi^2_"red" lt.eq 1.4$.

      *Relation to prior attempts.* Avoids unconstrained poles (Attempt 006 blacklist) and tests regularization orthogonally to Direction 1.

      *First discriminating attempt & signal.* Attempt 014 (`improve` on 012 or 013): keep if coupled-series $chi^2_"red"$ drops below `2.0`; pivot to explicit closed-channel audit if flat.
    ]
  ],
)

#v(3pt)
*Recommendation and path to holdout adjudication.* Requesting 4 trials for approval, balancing ~3 min runs against closing both remaining dev gates: 2 testing Direction 1 and its mode-cutoff uncertainty, and 2 testing Direction 2 and its closed-channel audit. Confirm promotion of `Candidate #8` (spectral Casida multipole response) to `## Selected` in `research/INSIGHTS.md`. Keep the `0 / 1` sealed holdout unspent until all 8 dev gates pass simultaneously.
