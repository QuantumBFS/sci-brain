---
name: how-to-analyze-dialog
description: Agentic trigger. Use when classifying exported research conversations by topic and analyzing their prompting patterns across six academic dimensions.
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

# Research Dialog Analysis

Classify exported research conversations by topic and tag user turns across six cognitive/discourse dimensions. Transcript acquisition belongs to `dump-chat-history`; advisor synthesis belongs to `create-advisor`.

## Phase 1: Derive an immutable analysis workspace

Never mutate the raw export directory. If conversations are not yet exported, invoke `dump-chat-history` first (passing through any source, date, project, or topic already given, without requesting a PDF unless asked).

For a `history.json` export, resolve `DUMP_HISTORY_DIR` (`dump-chat-history`) and derive turn files into a fresh workspace:

```bash
python3 "$DUMP_HISTORY_DIR/helpers/history.py" analysis <history.json> \
  --outdir docs/dialog/analysis/<run-slug>/input
```

For pre-existing session/turn JSON files, copy them into `docs/dialog/analysis/<run-slug>/input/` without filename collisions. Retain source entry IDs, timestamps, and branch order (noting when assistant messages were omitted from the export, and treating turn adjacency as transcript order rather than proof that a queued message caused a specific reply). Below, `<source>` denotes `analysis/<run-slug>` under `docs/dialog/`.

## Phase 2: Topic classification and human selection gate

Classify sessions in parallel batches (~20 JSON files per fast subagent, reading the first 3 to 5 user turns) into one slug from this closed taxonomy:

`skill-design`, `brainstorming`, `code-review`, `debugging`, `documentation`, `ci-cd`, `refactoring`, `research`, `plugin-management`, `slide-creation`, `paper-review`, `testing`, `configuration`, `project-setup`, `automated` (no real human prompts), or `other` (propose a slug + one-line description; promote to a new topic if `>= 3` sessions share it, else merge).

Move each session JSON from `input/` into `docs/dialog/<source>/<topic>/`, write `docs/dialog/<source>/topics.md` (table of `Topic | Sessions | Description` + `Total`), and **ask the user which topics to analyze in depth (or `all`)** before spending parallel deep-analysis tokens.

## Phase 3: Six-dimension turn tagging

For selected topics, dispatch parallel agents (~5 sessions per batch) to classify every user turn (questions, commands, confirmations, and pushbacks alike) using `classification-criteria.md`:

| Dimension | Values |
|---|---|
| `bloom` | `remember`, `understand`, `apply`, `analyze`, `evaluate`, `create` (tie-break upward) |
| `depth` | `{shallow,intermediate,deep}/<graesser-subcategory>` (always include subcategory, e.g. `deep/causal-antecedent`, `shallow/verification`) |
| `probe` | `clarification`, `assumption-probe`, `evidence-probe`, `perspective`, `implication`, `meta-question`, `none` (default `none`) |
| `presup` | `sound` (default), `existential-gap`, `factive-gap`, `loaded`, `complex`, `ambiguous`, `missing-context`, `leading` |
| `discourse` | `referential`, `display`, `rhetorical`, `confirmation-check`, `clarification-request`, `indirect-request` |
| `mechanism` | `knowledge-deficit`, `common-ground`, `action-coordination`, `conversation-control`, `exploration`, `debugging` (specific failure in mind), `undetermined` |

Attach a concise `note` whenever `presup != "sound"` or a tag call is non-obvious (`null` otherwise).

## Phase 4: Enriched JSON and aggregate summary

1. Write enriched per-session JSON in `docs/dialog/<source>/<topic>/<session-file>.json` preserving `source`, `session_id`, `topic`, `timestamp`, provenance IDs, and `turns: [{index, user, assistant, tags: {...}, note}]`.
2. Write `docs/dialog/<source>/summary.md` reporting total sessions analyzed (and `automated`/empty sessions skipped), total user turns, count + percentage breakdown across all six dimensions, per-topic pattern highlights, flagged presupposition issues (`session + turn`), and a 2 to 3 sentence characterization of the researcher's prompting style.
