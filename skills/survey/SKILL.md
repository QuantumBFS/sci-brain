---
name: survey
description: User trigger. Use when surveying a research topic into a knowledge base or writing a grounded literature, technology, or field assessment.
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

## Choose the mode

- **Explore and build the KB:** run Topic Survey below.
- **Write up an existing survey:** if `.knowledge/` is already populated and the user asks for a review or field assessment, start at `## Survey Report`.
- **Explore, fetch, and write:** run Topic Survey, invoke `how-to-download-ref --from-bib`, and continue to `## Survey Report`.

## Topic Survey

Use configured scholarly MCP servers (arXiv, Semantic Scholar, paper-search) alongside web search automatically; mention web-only coverage only if no scholarly MCP is available.

1. **Clarify (only if underspecified).** If the topic is broad or ambiguous, ask one narrowing question with 2 to 4 concrete framings; skip if the user's prompt is already specific.
2. **Pick search strategies (human choice) and fan out.** Recommend 3 to 4 strategies from the menu below with one-line reasons tailored to the topic, let the user adjust, and dispatch one parallel search worker per chosen strategy (collecting titles, one-line summaries, sub-themes, and every visible **DOI and arXiv ID**; no BibTeX yet):
   1. **Landscape mapping** — broad field overview (first-pass default)
   2. **Adjacent subfield** — neighboring research cluster
   3. **Cross-vocabulary** — same structural problem under another field's terminology
   4. **Cross-method** — competing experimental or computational techniques
   5. **Historical lineage** — earlier attempts, what failed, what unlocked recent work
   6. **Negative results** — impossibility bounds and documented failure modes
   7. **Benchmarks and datasets** — standard evaluation suites
3. **Deduplicate and let the user pick directions (human choice).** Merge duplicate papers across workers by DOI or title, keeping all collected DOIs/arXiv IDs, and present themed numbered clusters so the user chooses which directions enter the KB. If prior art already solves the user's exact proposed idea, stop immediately and ask whether they want to pivot to a different angle before building the KB.
4. **Build verified KB entries.** Pass the selected papers and IDs to `how-to-build-kb` (`skills/how-to-build-kb/SKILL.md`), targeting `<project>/.knowledge/` (or `--advisor <slug>` from `create-advisor`), which verifies metadata and writes `.raw/`, `references.bib`, `INDEX.md`, and `NOTES.md`. Never invent BibTeX from memory.
5. **Full-text fetch gate (human choice before bulk download).** Pull in any extra arXiv IDs or DOIs the user mentioned in chat via single-shot `how-to-download-ref`, then ask whether to **(a)** fetch and render all full-text PDFs (`how-to-download-ref --from-bib $KB/references.bib --kb $KB`, offering `## Survey Report` once done) or **(b)** stop with metadata + `NOTES.md`.

## Survey Report

Write a self-contained technical review or field assessment grounded in `.knowledge/`.

### Setup and Typst layout

Follow `skills/how-to-technical-writing/SKILL.md` for prose rules and `skills/how-to-write-ideas-report/references/writing-workflow.md` for KB loading, **`scope_refs.py` citation scoping** (fix dangling anchors first; cite the scoped subset rather than the entire `.bib`), recency gap-filling, and warning-free compile verification.

- Save to `articles/YYYY-MM-DD-<topic>-review.{typ,md,tex}` (respecting any path convention in `CLAUDE.md`/`AGENTS.md` and audience depth in `docs/discussion/user-profile.md`).
- For Typst, start from `skills/survey/template.typ`, copy `.knowledge/references.bib` beside the report as `references.bib`, update `#bibliography("references.bib", ...)` (removing all placeholder `Example2024`/`Example2025` citations and unused helpers). Keep its restrained layout: plain title + review date, 10 pt justified serif prose, one accent color, horizontal-rule `compare_table` / `problem_table` kept in page flow (`table.header(repeat: true)`), and explicit text urgency labels (`--input heading-font="Libertinus Serif"` for bundled-font builds).
- When `NOTES.md` is populated, draft the complete report end-to-end and compile for one review pass; on a cold-start report without `NOTES.md`, check alignment after the Overview before completing the body, and back every table claim with a citation.

### Four-section structure (organize by technical approach, never global "Pros/Cons")

1. **Overview** — two connected paragraphs without inline labels: (a) define the topic, why it matters, scope, and audience; (b) state the principal evidence-backed finding and the unresolved constraint motivating the key questions. Add a `stage` diagram only when relationships genuinely need one.
2. **Key Questions** — 2 to 5 subsections on open questions the field is trying to settle (`The question`, `Why it matters` for understanding and/or practical value, and `Where it stands` with citations; never attach method pros/cons to questions).
3. **Technical Approaches** — 3 to 6 method families (`Mechanism`, `Best evidence` leading with SOTA results rather than chronology, and `Assessment` using `#proscons` only for competing methods on the same task or prose for complementary ones), optionally followed by a `compare_table` on field-discriminating axes.
4. **Open Problems** — ranked `problem_table` of 4 to 8 cited problems (`No.`, `Problem`, `Why it matters`, `Who can act`, `Urgency`), followed by references. Keep the report neutral; after delivering it, ask once whether the user wants a separate personalized analysis of which 2 to 4 directions best fit their profile and smallest first experiment.
