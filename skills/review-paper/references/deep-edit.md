# Opt-in coauthor deep edit and journal-fit workflow

Load this guide from `review-paper` only when the user explicitly asks for line-by-line prose editing, `latexdiff` or marked-diff manuscript rewrites, or target-journal limit verification on `.tex`, `.typ`, or `.md` source files.

Sentence and paragraph rules come from `skills/how-to-technical-writing/SKILL.md` and `skills/how-to-technical-writing/checklist.md`. Notation and figure rules come from `skills/write-paper/SKILL.md`, `skills/write-paper/references.md`, and the model letter `skills/write-paper/sources/1807.01815_Ho2019_quantum-scars.md`. Knowledge-base and citation mechanics come from `skills/how-to-write-ideas-report/references/writing-workflow.md`.

## Nine coauthor guidelines and severity

| # | Guideline | Phase | Authority |
|---|---|---|---|
| 1 | One concept per sentence; split overloaded clauses | 1 | `how-to-technical-writing` |
| 2 | Define every concept and symbol before use | 1 | `write-paper` Notation Rulebook |
| 3 | One well-defined job and object per paragraph | 1 | `how-to-technical-writing` |
| 4 | DRY: state explanations and definitions once in the body and cross-reference elsewhere | 1 | this guide; Abstract, Intro, and Conclusions exempt |
| 5 | Display math reserved for emphasis, key steps, or figure-linked formulas | 1 | `write-paper` Notation Rulebook |
| 6 | Read the whole paper first and confirm the story brief before line critique | 0 | this guide |
| 7 | Reference every figure in text with zero orphan figures and explain striking features | 1 | `write-paper` Figure Rulebook |
| 8 | Verify bibliography metadata, citation support, standalone claims, and URLs | 2 | `review-paper` |
| 9 | Fit the target journal's fetched limits, required sections, and audience rules | 2.5 | this guide and `write-paper` Phase 1.5 |

Severity levels are `high` for wrong claims, undefined symbols, broken or unsupported citations, orphan central figures, or violated hard journal limits; `med` for clarity failures such as multi-concept sentences, drifting paragraphs, body repetition, or unmotivated display equations; and `low` for polish.

## Phase 0: Scope and story-brief confirmation

1. Confirm which deep passes the user wants to run across story brief, line-level writing under guidelines 1 to 5 and 7, reference and link verification, and journal fit. On a repeat run where an earlier `review-*.md` exists, default to changed text unless references or venue changed.
2. Read the whole manuscript and resolved bibliography from `\bibliography`, `\addbibresource`, `thebibliography`, or Typst `bibliography()`, falling back to `$KB/references.bib`, plus `$KB/INDEX.md`, `$KB/NOTES.md`, and `docs/discussion/user-profile.md` when present.
3. Write a compact story brief covering the story paragraph, scientific question and gap, numbered claimed contributions stated as verifiable properties, key results tied to figures or equations, and a one-line mission per section. Wait for the user to confirm or correct the story brief before generating line-level rewrites.

## Phase 1: Line-by-line writing, notation, and figure integration

Walk the manuscript and emit location-anchored findings naming the guideline, location and snippet, severity, one-sentence problem, and concrete fix calibrated to Ho et al. Leave passing passages untouched. Every finding must cite the rule or hunt-table row it serves. Check that each section delivers its confirmed mission and tags main results explicitly. Never propose deleting or inlining a display equation whose label is referenced elsewhere.

## Phase 2: Reference, claim, and link verification

Never invent BibTeX from memory. Run `python3 "$DOWNLOAD_REF_DIR/helpers/verify_bib.py" --bib "$BIB" --kb "$KB" --json` across every bibliography entry including uncited ones, confirm `unverifiable` or `high` and `med` mismatches across CrossRef, Semantic Scholar, MCP, and web fetch, offer repair via `how-to-download-ref`, sanity-check claim support and standalone numerical claims, and fetch every URL and DOI once.

## Phase 2.5: Journal fit

Never quote journal limits from memory. Detect the declared venue or reuse `template/README.md`, proposing 2 to 3 candidate venues if unset or skipping when no target venue is chosen. Fetch official publisher author guidelines in the current session, recording the URL and access date or marking unfetchable rows `unverifiable`. Measure actual word, figure, table, and reference counts with `detex`, `pandoc --to plain`, or `typst query`, check required statements such as data availability, author contributions, funding, and competing interests, and review abstract and opening framing against the journal's stated audience.

## Phase 3 and 4: Report delivery, marked diff, and compile-verified edits

1. Write `articles/<slug>/review-YYYY-MM-DD.md` containing the confirmed story brief and section missions, severity-ranked findings by guideline, reference and link verification table, journal-fit table or skipped note, and prioritized top fixes.
2. Ask the user which findings to apply and whether to preview a marked diff first or apply directly. Marked diff is the default.
3. In marked-diff mode, apply approved fixes to `main.proposed.tex`, `main.proposed.typ`, or `main.proposed.md`. Build `latexdiff main.tex main.proposed.tex > main.diff.tex` plus PDF for LaTeX, or `git diff --no-index --word-diff` into `review-YYYY-MM-DD.diff` plus compiled proposed PDF for Typst. Present a numbered change legend, merge only accepted numbers into the original file, and delete temporary `.proposed` and `.diff` copies afterwards.
4. Enforce exact-match and content-preservation guardrails in both modes. Assert that every target passage matches uniquely before replacement while preserving macros, environments, and labels, and check for unexpected pagination shifts. Language edits change how a sentence is written, never what it claims. Keep technical terms, recheck every number and qualifier, and leave fixes that touch quantifiers, hedges, missing justifications, `"not X but Y"` contrasts, or paragraph deletions as `% [reviewer]` comments in LaTeX, `// [reviewer]` comments in Typst, or HTML comments in Markdown.
5. Compile the edited manuscript with `latexmk`, `pdflatex`, or `typst compile`, or verify Markdown structure. Fix or revert any edit that breaks compilation so the author's manuscript is never left broken, report the real build output, and prepend a concise changelog to `review-YYYY-MM-DD.md`.

## Deep-edit verification checklist

- [ ] Whole manuscript and bibliography were read and the story brief was confirmed before line-level rewrites.
- [ ] Every bibliography entry was screened with `verify_bib.py`, mismatches were checked across CrossRef, Semantic Scholar, MCP, and web fetch, and every URL and DOI was fetched once.
- [ ] Official journal guidelines were fetched live with URL and access date recorded, or the journal-fit pass was explicitly marked skipped or unverifiable.
- [ ] Findings were written to `articles/<slug>/review-YYYY-MM-DD.md` grouped by guideline and ranked by severity, and edits were applied only after user approval via marked diff or direct mode.
- [ ] Every edited passage matched uniquely, content-changing items stayed as `[reviewer]` comments, compilation succeeded or offending edits were reverted, and a changelog was prepended to the report.
