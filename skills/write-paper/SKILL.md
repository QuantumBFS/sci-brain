---
name: write-paper
description: User trigger. Use when drafting or revising a scientific manuscript with real results.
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

# Paper Writer

Working rules for drafting scientific manuscripts with **completed results**, distilled from John Martinis's *Notes on Writing a Scientific Paper*, Jan von Delft's *Style Guide*, and the model letter Ho et al., PRL 122, 040603 (2019) (`sources/1807.01815_Ho2019_quantum-scars.md`, mapped in `references.md` §C). Push back if results do not exist yet; upstream proposals belong to `how-to-write-ideas-report` and field reviews to `survey`.

Use `skills/how-to-write-ideas-report/references/writing-workflow.md` for KB loading, reference scoping, citation verification, and compile checks, and `skills/how-to-technical-writing/SKILL.md` (`checklist.md` for final passes) for sentence and paragraph prose rules.

## High-level wisdoms (override everything else)

1. **Figures first, prose second.** If you cannot tell the story in 4 to 8 figures, you do not yet know the story. Draft every figure and lock their sequence before writing section prose.
2. **Write the 95%-read elements last, iterate them most.** Almost every reader reads only title, abstract, introduction, figures + captions, and conclusions. Draft Methods, Results, and Analysis first to cross the activation barrier; write and polish the high-leverage five at the end when you finally know what the paper says.
3. **Tag every main result explicitly.** Include one sentence per flagship claim stating *"This figure / equation / observation is our (first / second) main result."* Never assume the reader will spot the punchline.
4. **Never plot arbitrary units.** An `"a.u."` axis hides normalization; convert to a dimensionless ratio, calibrated physical unit, or control baseline.
5. **Redesign awkward notation immediately.** Rewrite cost grows linearly with pages written; reader decoding cost is far worse.

## Workflow and human decision gates

Do not reorder these phases; long-running drafting waits on two human decisions (venue and story).

### Phase 0: Load context
Load `$KB/NOTES.md` and scoped references per `skills/how-to-write-ideas-report/references/writing-workflow.md`, plus any prior `docs/discussion/*-brainstorm-ideas-log.md`, `docs/discussion/user-profile.md`, and existing partial drafts under `articles/`. If the literature base is missing, ask for the source files or suggest `survey` before drafting.

### Phase 1: Draft figures and one-line caption spines
Draft every intended figure first (`articles/YYYY-MM-DD-<paper-slug>/figures/`) and order them from simple data to complex analysis to flagship theory comparison (4 to 6 for a letter, 6 to 10 for an article). Apply the Figure Rulebook below and write a one-sentence plain-language summary of what each figure establishes.

### Phase 1.5: Target venue and template gate (human decision)
Store the manuscript under `articles/YYYY-MM-DD-<paper-slug>/` (`main.typ` or `main.tex`, `references.bib`, `figures/`). Before proposing story lines, settle the target journal with the user. If undecided, propose 2 to 3 venues with tradeoffs (audience, length/figure limits, novelty bar, format) or let the user choose **"no target yet"** explicitly. When a venue is chosen, fetch the official publisher instructions and template into `articles/YYYY-MM-DD-<paper-slug>/template/`, recording the source URL, access date, article type, and limits in `template/README.md`. If the official template cannot be downloaded, explain why, record the instructions URL in `template/README.md`, and ask the user before proceeding with a generic draft. Default to `.typ` only when no venue template applies; use `.tex` (or the journal's required format) otherwise.

### Phase 1.6: Story-line gate (human decision)
Using the figures, caption spines, KB context, and venue constraints, propose **1 to 3 candidate narratives** (central claim in one sentence, figure order and roles, hierarchy of main results, venue fit, and what gets de-emphasized). Do not draft prose until the user selects or synthesizes the story.

### Phase 2: Telegram outline
Map section headings -> bullet points -> where each figure, equation, and explicit main-result sentence lands. Share for quick alignment while revision is still cheap.

### Phase 3: Draft body in activation-friendly order
1. **Theory / Methods** — minimum apparatus for an expert to reproduce the work; spell out tricky or non-standard steps fully, cite standard ones.
2. **Results & Analysis** — walk every figure's axes, trends, and error sources; plot data as points with error bars and theory as lines (arranged as straight lines whenever possible). Discuss both deviations exceeding error bars (systematics) and error bars dwarfing deviations (overestimated uncertainty).
3. **Rough Introduction** — four beats in four paragraphs (per Ho et al.): field question and stake, prior work and gap, what this paper does, and forward pointers to main figures/equations.
4. **Conclusions** — technical restatement now that the reader has the apparatus, plus one paragraph on implications and next experiments, followed by acknowledgments.

### Phase 4: Body + language passes, then high-leverage polish
1. Check notation consistency and verify every striking visual feature (peak, kink, jump, crossover) is explained in text, ideally with a back-of-envelope scale.
2. Run a dedicated **language pass** using the hunt table and `checklist.md` in `skills/how-to-technical-writing/SKILL.md` — change *how* sentences are written, never *what* they claim, and recheck every number and qualifier.
3. Write and polish **Abstract** (four moves: system, method, finding, implication), **Title** (specific, scannable), **Introduction**, and **Conclusions** last. Compile warning-free before handing over, and recommend an out-of-coauthor expert read before submission.

## Figure Rulebook

- **Three viewing contexts at once:** inline journal column, projected talk slide, and grayscale print.
- **Line weight and encoding:** curve thickness `>= 2`; saturated dark colors paired with distinct line styles (solid, dashed, dash-dot) and referenced in captions by line style rather than color alone.
- **Typography and in-plot labels:** axis/legend text at least `2/3` of body font size; place key fixed parameters (`T = 0`, `V_g / Gamma = 1`) inside the frame so figures travel cleanly to talks.
- **Dimensionless axes** wherever possible (`G / G_0`, `T / Gamma`), except when matching dimensional experimental benchmarks.
- **Self-sufficient captions:** define every plotted symbol, state the trend, and identify line styles so a reader skimming title + abstract + figures gets the paper.

## Notation Rulebook

- **Define every symbol before use** in logical dependency order; never reuse a letter for two meanings within nearby sections (signal unavoidable shifts explicitly: *"Henceforth X denotes..."*).
- **Compact vs. explicit equations:** keep intermediate algebra compact when an expert can fill it in; display equations explicitly only for non-obvious tricks, key intermediates cited later, flagship results, or curves plotted in a figure (cross-referencing the figure).

## Source material

- `skills/how-to-technical-writing/SKILL.md` and `checklist.md` — shared prose rules, hunt table, and content-preservation guardrails.
- `references.md` — distilled Martinis (2012) and von Delft rules plus the move-by-move walkthrough of `sources/1807.01815_Ho2019_quantum-scars.md` (§C) and `sources/NotesOnWritingPaper12.pdf`.
