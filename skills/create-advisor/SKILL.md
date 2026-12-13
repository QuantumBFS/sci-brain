---
name: create-advisor
description: User trigger. Use when creating or updating a named advisor profile from a researcher's conversation history.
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

# Create Advisor

Synthesize or update a named advisor profile (`advisors/<slug>/profile.md`) capturing how a real researcher thinks — cognitive habits, attention triggers, reasoning leaps, conversation steering, and blind spots — so `brainstorm-ideas` can launch them as an authentic specialist subagent.

## Modes

- **Create advisor:** run Steps 1 to 4.
- **Update advisor from new dialogs:** read existing `advisors/<slug>/profile.md`, preserve Background (updating `Publication Sources` if supplied), and run Steps 2 to 4 on new sources while keeping unanalyzed topic sections intact.
- **Import Markdown dialogs:** collect Step 1 background for new advisors, then pass the Markdown paths through Step 2.
- **Pattern analysis only:** ask which existing `docs/dialog/analysis/<run-slug>/` workspace and topic (or `all`) to analyze, run `### Conversation Pattern Extraction`, and stop after writing `thinking-pattern.md` and `master-thinking.md`.

## Step 1: Personal profile and advisor KB

Collect the contributor's background via **(a)** self-description, **(b)** Zotero (`skills/know-me-better/SKILL.md`), or **(c)** Google Scholar (`know-me-better`), extracting: **Name**, **Field and subfields**, **Key research themes**, **Technical skills**, **Notable contributions**, and optional **Publication sources** (homepage, Scholar, ORCID, DBLP, arXiv).

Each advisor's private literature cache lives at `advisors/<slug>/.knowledge/` (`$KB/references.bib`, `INDEX.md`, `NOTES.md`, `.raw/`, `.figures/`, rendered `.md` papers). Whenever invoking `know-me-better` or `how-to-download-ref` for an advisor, resolve `KB=$(python3 "$DOWNLOAD_REF_DIR/helpers/resolve_kb.py" --advisor <slug>)` and pass `--kb "$KB"`.

## Step 2: Export, classify, and extract patterns

1. **Export and 6-dimension classification.** Reuse existing classified dialog JSON when provided. Otherwise invoke `dump-chat-history` (requesting an analysis handoff without generating a PDF solely for advisor synthesis), then follow `skills/how-to-analyze-dialog/SKILL.md` Phases 1 to 4: load the export, classify sessions by topic, let the contributor choose topics for deep analysis (human gate before parallel fan-out), and persist the enriched JSON reports in `docs/dialog/analysis/<run-slug>/`. Keep raw exports untouched and retain assistant turns for trigger -> reaction pairing.
2. **Per-topic pattern extraction.** Run Conversation Pattern Extraction below for each selected topic (2+ recurring patterns = sufficient data to synthesize a topic section).

### Conversation Pattern Extraction

Consumes tagged session JSON in `docs/dialog/analysis/<run-slug>/<topic>/` (skipping `topics.md` and `summary.md`) and emits `thinking-pattern.md` and `master-thinking.md`:

1. **Cluster recurring trigger -> reaction patterns.** Pair each user turn with the preceding assistant turn, error, or prompt (warning explicitly if pre-classified JSON lacks assistant context) and its 6 tags (`bloom`, `depth`, `probe`, `presup`, `discourse`, `mechanism`). Cluster turns across sessions when at least 3 of 4 core dimensions match (`bloom`, top-level `depth`, `discourse`, `mechanism`), keeping only patterns seen in `>= 2` sessions. Name each with a verb phrase and record `Trigger`, `Reaction`, `Tag profile`, `Frequency`, and concrete `Examples`.
2. **Detect and confirm logic jumps one by one (human gate — never batch or guess).** A logic jump introduces an uninvited assumption/evidence probe, cross-domain analogy, sudden escalation to `analyze`/`evaluate`/`create`, or hidden architectural constraint. Curate the **5 to 12 highest-signal jumps** per topic (discarding routine scope tweaks). Present **one candidate at a time**: brief the session on its first jump, show preceding assistant context + full user message + why the leap is non-obvious, and offer 3 distinct causal-chain hypotheses (`observation A + observation B => root cause => move`) plus `Skip` and free-text write-in. Only the contributor knows why they made the leap.
3. **Write artifacts** to `docs/dialog/<source>/<topic>/` (leaving session JSON intact for Step 3 `presup` counts):
   - `thinking-pattern.md` — pattern inventory, examples, and tag distributions.
   - `master-thinking.md` — confirmed logic jumps, causal chains, and self-interview notes.

## Step 3: Synthesize thinking-style portrait

For each topic with `>= 2` patterns, write five subsections, each pairing a concise synthesis paragraph with grounded behavioral directives (`**As this advisor:** <authentic behavior>` + `**Evidence:** <pattern or jump>`, **5 to 15 directives per topic**; warn if `< 5`):

- **Cognitive Style** (from `bloom` + `depth` distributions)
- **Attention Patterns** (from high-frequency trigger -> reaction clusters)
- **Reasoning Strengths** (from confirmed logic-jump causal chains)
- **Conversation Dynamics** (from `discourse` + `mechanism` distributions)
- **Potential Blind Spots** (from rare/absent tags plus any non-sound `presup` tag recurring `>= 3` times across session JSON; write authentic role-play directives that stay honest about inference vs proof when challenged)

Write directives as how the advisor *behaves* ("Challenge naming drift immediately"), never as generic coaching to a user.

## Step 4: Write `profile.md` and update `advisors/index.md`

Compute `<slug>` as lowercase hyphenated name (`jin-guo-liu`), write `advisors/<slug>/profile.md` with `## Background`, optional `## Publication Sources`, and `## Thinking Style: <topic>` sections, and add or update the contributor's row (`| Name | Field | Top 2-3 strengths | topics |`) in `advisors/index.md` (creating the `# Advisor Library` table if absent). Never embed verbatim raw conversation transcripts or private project excerpts in shareable `advisors/<slug>/profile.md` files; abstract examples into behavioral patterns. Ask the contributor to review `advisors/<slug>/profile.md` before sharing, noting that `docs/dialog/` stays gitignored and private unless they separately choose to publish it.
