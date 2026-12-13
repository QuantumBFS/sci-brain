---
name: how-to-review-figure
description: Agentic trigger. Use when judging the visual design of a figure, plot, or diagram against a scientific-plot rubric.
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

Before running the examples, set `REVIEW_FIGURE_DIR` to the absolute directory of `how-to-review-figure`. Quote these variables as shown.

# Figure Taste

Source-aware, report-only, terminal-first visual design review of figures, plots, and diagrams. Never score a figure before viewing its rendered raster; never edit the figure or its source directly. Figure-text integration belongs to `review-paper`; authoring figures belongs to `write-paper`. Detailed per-rule criteria live in `skills/how-to-review-figure/checklist.md`.

## The 18-rule rubric

Rules `G1–G11` apply to every figure; `S1–S9` add on for quantitative scientific plots (`S4/S6/S10` are intentionally reserved):

| ID | Rule | Scope |
|---|---|---|
| G1 | **Alignment** — shared grid and baselines | all |
| G2 | **Proximity** — related items grouped, unrelated separated | all |
| G3 | **Edge padding** — breathing room from frame borders | all |
| G4 | **Unified color** — restrained, coherent palette | all |
| G5 | **Clear focus** — main takeaway stands out without competing highlights | all |
| G6 | **Reading order / hierarchy** — clear visual entry point and progression | all |
| G7 | **Consistent sizing & spacing** — uniform gutters and peer element sizes | all |
| G8 | **Contrast & legibility** — text and strokes distinct from background | all |
| G9 | **Colorblind / grayscale-safe** — line styles/labels carry meaning beyond color | all |
| G10 | **No overlap / clipping / occlusion** — zero collisions or cut-off labels | all |
| G11 | **Consistent typography** — 1 to 2 font families with disciplined size steps | all |
| S1 | **Text large enough** — legible at final display width | plots |
| S2 | **Lines strong enough** — data curves and markers carry sufficient weight | plots |
| S3 | **Efficient use of space** — data fills the frame without dead regions | plots |
| S5 | **Minimize chartjunk** — no 3D gimmicks, heavy grids, or decorative fills | plots |
| S7 | **Legend & direct labeling** — unambiguous, non-occluding; direct labels preferred | plots |
| S8 | **Cross-panel consistency** — shared scales/colors and uniform `(a)(b)` tags | plots |
| S9 | **Resolution / format** — vector preferred; zero blur at display size | plots |

**Severity:** `high` = breaks readability or meaning (illegible at target width, clipped data/labels, meaning lost in grayscale, occluded data); `med` = hurts clarity (excess colors, weak hierarchy, chartjunk, thin lines, wasted space); `low` = minor polish.

## Workflow

1. **Resolve target and display context.** Use explicit path(s), or auto-detect in `images/`, `figures/`, and the working directory (ask which file only when multiple candidates exist and intent is ambiguous). Infer display context from surrounding manuscript or slide files when obvious; otherwise assume **paper double-column (~3.4 in wide)** and state that assumption so the user can override it.
2. **Render to a viewable PNG and read source.**
   ```bash
   python3 "$REVIEW_FIGURE_DIR/helpers/render.py" <path> [--dpi 200] [--allow-exec]
   ```
   Pass `--allow-exec` for matplotlib `.py` scripts **only after explicit user confirmation** (executing arbitrary Python requires human consent); otherwise inspect existing rendered output or ask for a PNG. View the produced raster directly and read any `.py`, `.typ`, or `.svg` source as text so fixes cite exact lines and parameters.
3. **Classify and score.** State whether each figure is a **scientific plot** (`G1–G11` + `S1–S9`) or **general/schematic** (`G1–G11` only). Walk `skills/how-to-review-figure/checklist.md` against the target display width, grounding every non-pass finding (`{rule, rating: pass|warn|fail, location, one-sentence observation, concrete line/parameter fix, severity}`) in what is visible in the raster and source, and marking subjective aesthetic calls explicitly as opinion.
4. **Deliver in terminal.** Print the header (file, classification, assumed display width), compact scorecard table (`✓ / ⚠ / ✗` + one-line note), severity-ranked findings (`high -> low`), and top 3 highest-leverage fixes (plus a brief cross-figure consistency note on multi-figure runs). Write `figure-review-YYYY-MM-DD.md` only if the user asks to save it.
