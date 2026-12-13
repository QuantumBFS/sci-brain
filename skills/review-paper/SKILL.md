---
name: review-paper
description: User trigger. Use when reviewing, commenting on, or fact-checking an existing manuscript, including its references.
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

Before running the examples, set `DOWNLOAD_REF_DIR` to the absolute directory of `how-to-download-ref`. Quote these variables as shown.

# Paper Reviewer

Comment-first, non-destructive review of an **existing** scientific manuscript (`.tex` primary, `.typ` and `.md` supported). Redirect scratch drafting to `write-paper` and field assessments to `survey`.

Sentence and paragraph rules come from `skills/how-to-technical-writing/SKILL.md` (`checklist.md`); notation and figure rules come from `skills/write-paper/SKILL.md` (`references.md` and model letter `sources/1807.01815_Ho2019_quantum-scars.md` for rewrite calibration); KB and citation mechanics come from `skills/how-to-write-ideas-report/references/writing-workflow.md`; process checklist lives in `checklist.md`.

## Nine review guidelines and severity

| # | Guideline | Phase | Authority |
|---|---|---|---|
| 1 | One concept per sentence; break overloaded clauses | 1 | `how-to-technical-writing` |
| 2 | Define every concept and symbol before use | 1 | `write-paper` Notation Rulebook |
| 3 | One well-defined job and object per paragraph (body locality) | 1 | `how-to-technical-writing` |
| 4 | DRY: state explanations and definitions once in the body; cross-reference elsewhere | 1 | this skill (Abstract/Intro/Conclusions exempt) |
| 5 | Display math reserved for emphasis, key steps, or figure-linked formulas | 1 | `write-paper` Notation Rulebook |
| 6 | Read the whole paper first; confirm the story brief before local critique | 0 | this skill |
| 7 | Every figure referenced in text (no orphan figures) and striking features explained | 1 | `write-paper` Figure Rulebook |
| 8 | Verify bibliography metadata, citation support, standalone claims, and URLs | 2 | this skill |
| 9 | Fit the target journal's fetched limits, required sections/statements, and audience rules | 2.5 | this skill + `write-paper` Phase 1.5 |

**Severity:** `high` = wrong, misleading, undefined symbol, broken/unsupported citation, orphan central figure, or violated hard journal limit; `med` = hurts clarity (multi-concept sentence, drifting paragraph, body repetition, unmotivated display equation); `low` = polish.

## Phase 0: Scope and story-brief gate (human decisions)

1. **Choose passes before deep work.** Resolve the manuscript path (`articles/<slug>/` or working directory) and ask which passes to run: **(1) High-level story**, **(2) Writing (guidelines 1–5, 7)**, **(3) Facts, references, and links**, **(4) Journal fit**. Default to all four on a first review; if an earlier `review-*.md` exists, propose running **(2)** on changed text only plus **(3)/(4)** if references or target venue changed (or if **(4)** was never checked previously).
2. **Read the whole manuscript and bibliography.** Resolve `\bibliography` / `\addbibresource` / `thebibliography` / Typst `bibliography()` first, falling back to `$KB/references.bib`. Load `$KB/INDEX.md`, `$KB/NOTES.md`, and `docs/discussion/user-profile.md` when present.
3. **Confirm the story brief first (mandatory gate).** Local nitpicks that misread the paper's mission waste an author's time. Write a compact brief in the paper's terms — **Story** (one paragraph), **Scientific question & gap**, **Numbered claimed contributions**, **Key results** (with figure/equation anchors), and a **one-line mission per section**. If option (1) was selected, attach high-level findings checking problem significance (suggesting `survey` rather than guessing if the KB is too thin), whether each contribution states a verifiable property rather than an activity (`"we study"`), whether data/baselines/error bars match claim strength, and whether the abstract and main figure surface the flagship result. **Wait for the user to confirm or correct the story brief before running Phases 1 to 3.**

## Phase 1: Writing, notation, and figure integration (option 2)

Walk the manuscript and emit location-anchored findings (`{guideline, location + snippet, severity, one-sentence problem, concrete fix}`) calibrated to Ho et al. Leave passing passages untouched; every finding must cite the rule it serves. Apply guidelines 1–5 and 7 plus a per-section check that each section delivered its Phase-0 mission and named its main results explicitly. Never propose deleting or inlining an equation whose label is referenced elsewhere.

## Phase 2: Fact and reference verification (option 3)

Never invent BibTeX from memory.

1. **Screen every bibliography entry** (including uncited ones):
   ```sh
   python3 "$DOWNLOAD_REF_DIR/helpers/verify_bib.py" --bib "$BIB" --kb "$KB" --json
   ```
   This compares `title`, `authors`, `year`, `venue`, `volume`, `pages`, and `DOI` against cached metadata and Semantic Scholar's batch API.
2. **Confirm actionable mismatches.** Manually verify any `unverifiable` entry or `high`/`med` mismatch across **CrossRef -> Semantic Scholar -> MCP -> web fetch** before reporting; offer repair via `how-to-download-ref`.
3. **Check citations, claims, and links.** Verify every cited key resolves, sanity-check that cited works support key claims (flag uncertainty rather than asserting), web-check standalone numerical/factual claims covering main results (never silently altering a claim), and fetch every URL/DOI once to flag dead or misdirected links.

## Phase 2.5: Journal fit (option 4)

Never quote journal limits from memory. Detect the declared class/venue or reuse `template/README.md` (proposing 2 to 3 venues if unset, or skipping if the user chooses "no target yet"). Fetch the official publisher guidelines in this session (recording URL and access date, or marking rows `unverifiable` if unreachable), measure actual word/figure/table/reference counts (`detex`, `pandoc --to plain`, or `typst query`) and required statements, and check abstract/opening framing against the journal's stated audience guidance.

## Phase 3 & 4: Deliver report and apply approved edits (human gate)

1. Write `articles/<slug>/review-YYYY-MM-DD.md`: story brief + section missions, severity-ranked findings by guideline, reference/link verification table, journal-fit table, and top prioritized fixes (noting any skipped pass).
2. Ask the user **which findings to apply** and whether to preview a **marked diff** (default) or **apply directly**.
3. **Marked-diff default:** apply approved fixes to `main.proposed.{tex,typ,md}`; build `latexdiff main.tex main.proposed.tex > main.diff.tex` + PDF for LaTeX, or `git diff --no-index --word-diff` into `review-YYYY-MM-DD.diff` (+ compiled proposed PDF for Typst); present a numbered change legend and merge only accepted numbers into the original, then clean up temporary `.proposed` / `.diff` copies.
4. **Content-preservation and exact-match guardrails (both modes):** assert that every target passage matches uniquely before replacing (preserving macros, environments, and labels) and check for unexpected pagination shifts. Language edits change *how* a sentence is written, never *what* it claims — keep technical terms, recheck every number and qualifier, and insert `% [reviewer] ...` (LaTeX), `// [reviewer] ...` (Typst), or HTML comments (Markdown) whenever a fix touches quantifiers, hedges, missing justifications, or paragraph cuts.
5. **Compile-verify and rollback on failure:** run `latexmk` / `pdflatex` or `typst compile` (or verify Markdown structure), fix or revert any offending edit (including in direct mode) so the author's manuscript is never left broken, paste the real build outcome, and prepend a concise changelog to `review-YYYY-MM-DD.md`.
