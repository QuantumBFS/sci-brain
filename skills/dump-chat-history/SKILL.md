---
name: dump-chat-history
description: User trigger. Use when exporting original conversations from selected harnesses and dates as a faithful transcript or a topic-titled Typst and PDF field note.
---

## Installed resources

Own history acquisition, source reconciliation, and faithful transcript export.
`how-to-analyze-dialog` owns research-topic classification and six-dimension
prompt analysis; `create-advisor` owns advisor profiles. Exporting alone never
triggers analysis unless requested.

Resolve this loaded `SKILL.md` to its real path before finding `helpers/`,
`references/`, or `assets/`; copied or symlinked skills need not be siblings.
Set `DUMP_HISTORY_DIR` to that absolute skill directory while keeping the working
directory at the user's project. Locate downstream skills by public name.

## 1. Select harnesses and date window first (human gate)

Before reading any conversation store, settle **which harness(es)** and **from when** (honoring choices already supplied by the user or a calling skill). Present the full menu rather than only locally detected clients: Codex, Claude Code, Antigravity (`agy`), pi agent, OpenCode, DeepSeek, Kimi Code, Gemini CLI, GitHub Copilot CLI, Cursor, Windsurf, Aider, Cline / Roo Code, another named harness (free text, never "etc"), or supplied JSON/JSONL/Markdown exports.

Ask for a start date or relative window (`since 1 September`, `past week`, or `all available history`) and resolve exact `[start, end)` bounds in the user's timezone (defaulting `end` to now and date-only starts to local midnight; ask if timezone is unknown). Resolve project/topic scope from context or ask once. Default output is JSON + Markdown transcript; render Typst/PDF when requested (prompting field note shows human turns by default while keeping assistant turns in JSON; full-dialog view shows both).

## 2. Retrieve and reconcile verbatim

Read only the selected harness sections in [references/sources.md](references/sources.md):

- **Read-only store access.** Never compact, resume, migrate, or mutate a live session, and never copy credentials or unrelated home-directory files into the workspace.
- **Filter at message level, not file mtime.** Old sessions often hold new turns; mark surrounding context outside `[start, end)` explicitly, and include undated records only if the user opts in without claiming exact date coverage.
- **Recover true human submissions.** Separate typed prompts, queued steering, structured answers, and pasted text from tool results, system injections, subagent dispatches, and compaction summaries. Deduplicate by record ID/lifecycle rather than identical text (two separate `"yes"` turns both stay).
- **Zero text alteration.** Never trim, spell-fix, paraphrase, or execute recovered prompts. `helpers/extract_dialog.py` and `helpers/parse_md_dialog.py` are staging aids only — `parse_md_dialog.py` strips Markdown formatting and fabricates timestamps from file `mtime`, so never treat its cleaned text as verbatim or its `mtime` as conversation time. Always reconcile against raw source records before writing `history.json`.

## 3. Render transcript and optional Typst PDF

Stage `history.json` per [references/export-format.md](references/export-format.md) into a temporary file first because `history.py render` requires `--outdir` to be a fresh, non-existent folder (`docs/chat-history/<date>-<topic>` by default, or any user-requested path; keep personal histories uncommitted unless publication was explicitly requested). Title the export by **topic** (`"Designing the Problem Reductions Website"`), never by prompt count (`"Twenty-eight Prompts"`):

```bash
STAGED_JSON=$(mktemp "${TMPDIR:-/tmp}/chat-history.XXXXXX.json")
# write reconciled export JSON to "$STAGED_JSON", then render into a fresh folder:
python3 "$DUMP_HISTORY_DIR/helpers/history.py" render "$STAGED_JSON" \
  --outdir docs/chat-history/<date>-<topic>
mv "$STAGED_JSON" docs/chat-history/<date>-<topic>/history.json
```

When a PDF is requested, run `typst compile report.typ report.pdf` in that output directory (`--input heading-font="Libertinus Serif" --input body-font="Libertinus Serif"` for bundled-font builds), verify via text extraction and page inspection that every selected prompt (and every assistant turn in full-dialog mode) appears without clipping or orphan headings, and deliver `history.json` + `report.typ` + `report.pdf` (or `history.json` + `transcript.md` for transcript-only requests).

## 4. Optional handoff to research analysis

Only when `how-to-analyze-dialog` or `create-advisor` was requested, derive turn files without touching the canonical export:

```bash
python3 "$DUMP_HISTORY_DIR/helpers/history.py" analysis <history.json> \
  --outdir docs/dialog/analysis/<run-slug>/input
```
