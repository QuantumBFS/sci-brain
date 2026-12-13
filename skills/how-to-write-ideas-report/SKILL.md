---
name: how-to-write-ideas-report
description: Agentic trigger. Use when writing a proposal-style ideas report from a finished brainstorm-ideas session or a chosen research direction.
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


**Path conventions:** `docs/discussion/` and `articles/` resolve from the **project working directory**; resource paths follow Installed resources above.

# Write an ideas report

Write a concise, numbers-first research proposal after a `brainstorm-ideas` session converges on a direction, or directly from a past session log or chosen idea. Redirect field assessments to `survey` report mode and completed-results manuscripts to `write-paper`.

### Setup

Follow `skills/how-to-technical-writing/SKILL.md` for prose rules and `skills/how-to-write-ideas-report/references/writing-workflow.md` for context loading, reference scoping, gap-filling, format selection, and build checks.

- Primary source: `docs/discussion/*-brainstorm-ideas-log.md` (ask which one only when several exist and the request is ambiguous; if no log exists, draft directly from the user's supplied idea and notes), plus `docs/discussion/user-profile.md` when present. When handed off from `brainstorm-ideas` Phase 3, carry context forward without re-asking.
- Save to `articles/YYYY-MM-DD-<topic>-ideas-report.{typ,md,tex}`. When citations are used, copy `.knowledge/references.bib` into `articles/references.bib` (beside the report), point `#bibliography("references.bib", ...)` at it, and replace every `@Example2024` and `@Example2025` placeholder citation (or omit `#bibliography(...)` when no references are cited).
- Default directly to one-pass Typst (starting from `skills/how-to-write-ideas-report/template.typ`) unless `CLAUDE.md`/`AGENTS.md`, a venue template, or the user specifies another format. Keep its two-column proposal sheet density: a claim-led title stating the concrete gain rather than the activity, a four-sentence opening pitch with baseline numbers, the `Why it is hard` / `What is new` callout, `proposal_table` comparisons, `source_tag` provenance badges (`PAPER`, `MODEL`, `ESTIMATE`), and a compact CeTZ figure when a working window or reduction clarifies the bet. Pass `--input heading-font="Libertinus Serif"` for headless builds without system fonts.

### Proposal structure

State numbers and mechanisms before adjectives, and distinguish measured facts from estimates throughout:

1. **Opening pitch, Why it is hard, What is new** — research question, baseline bottleneck with numbers, coupled constraints that block naive fixes, and the exact novelty claim.
2. **What we gain and why now** — concrete payoff table (baseline vs proposed), what recent shift made it tractable, and the researcher's specific advantage.
3. **The idea** — defining mechanism, cross-field connection, and a quantitative working-window or architecture figure when helpful.
4. **Why it should work** — evidence table pairing each supporting fact with published results (`PAPER`), prototype runs (`MODEL`), or scaling calculations (`ESTIMATE`).
5. **What could stop it** — honest risk rating (`How we rate the risk`, including an explicit success-odds judgment and weakest assumption) plus specific failure modes.
6. **Minimum Viable Experiment** — the cheapest decisive first test, followed by explicit **Go** (Success Signal), **Hope** (Hope Signal), and **Pivot** (Pivot Signal) thresholds.
7. **Plan, Target Venue, and Where the numbers come from** — ordered milestones, target venue and what remains publishable if the test is negative, explicit provenance of every calculated or estimated number, and verified references from `.knowledge/references.bib`.

### Finish

Apply Polya's look-back check (can the core estimate be checked a second independent way, and is the decisive test unmistakable at a glance?), then run the shared workflow's warning-free compile, citation, and bibliography checks.
