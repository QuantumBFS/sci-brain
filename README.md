<p align="left">
  <img src="assets/logo.svg" alt="sci-brain" height="60">
</p>

Research skills for [Claude Code](https://claude.ai/claude-code), [Google Antigravity (`agy`)](https://antigravity.google), [Codex](https://github.com/openai/codex), [OpenCode](https://github.com/opencode-ai/opencode), and [pi](https://github.com/earendil-works/pi). Survey a topic into a verified local knowledge base, brainstorm directions with specialist advisor personas, run validator-scored autoresearch loops, and draft Typst or LaTeX proposals, manuscripts, reviews, and talks.

## Install

**Claude Code:**

```
/plugin marketplace add QuantumBFS/sci-brain
```

**Antigravity (`agy` CLI, IDE, and App):** install as a native plugin or symlink live skills — see [`.agy/INSTALL.md`](.agy/INSTALL.md):

```bash
git clone https://github.com/QuantumBFS/sci-brain.git ~/.gemini/sci-brain
agy plugin install ~/.gemini/sci-brain
```

**pi:** install the npm package (or symlink via [`.pi/INSTALL.md`](.pi/INSTALL.md)):

```bash
pi install npm:sci-brain
```

**Codex / OpenCode:** clone this repo and symlink each skill directory into your agent's discovery path (`~/.agents/skills/` is shared across `agy`, Codex, and pi) — see [`.codex/INSTALL.md`](.codex/INSTALL.md) or [`.opencode/INSTALL.md`](.opencode/INSTALL.md). Or ask your agent directly:

```
Install the plugin/skills from https://github.com/QuantumBFS/sci-brain
```

> **Optional toolchain** for full-text PDF extraction and Typst PDF compilation: `python3 -m pip install --user pymupdf4llm` and [`typst`](https://typst.app) (`>= 0.14`).

## Skills

Two kinds, told apart by the first words of each skill's description. **User trigger** skills are the goals you invoke directly (`/survey`, `/brainstorm-ideas`, `/autoresearch`, `/write-paper`). **Agentic trigger** skills (`how-to-*`) are modular procedures the agent loads on demand while serving one of those goals; you can also call them directly. Each table row mirrors the skill's frontmatter description (test-enforced).

### User trigger — invoke by need

| Skill | Use when |
|---|---|
| [`survey`](skills/survey/) | surveying a research topic into a knowledge base or writing a grounded literature, technology, or field assessment. |
| [`brainstorm-ideas`](skills/brainstorm-ideas/) | brainstorming research ideas with a Socratic collaborator who learns your background and helps find a problem worth attacking. |
| [`know-me-better`](skills/know-me-better/) | you want the agent to learn your research style from your papers (Zotero, PDF folder, or Google Scholar) so it speaks your language. |
| [`autoresearch`](skills/autoresearch/) | starting, resuming, or checking an autoresearch campaign — topics, evidence base, sealed validator, then validator-scored attempt loops. |
| [`write-paper`](skills/write-paper/) | drafting or revising a scientific manuscript with real results. |
| [`review-paper`](skills/review-paper/) | reviewing, commenting on, or fact-checking an existing manuscript, including its references. |
| [`write-slides`](skills/write-slides/) | building a Typst + Touying slide deck for a scientific talk, lecture, or briefing. |
| [`dump-chat-history`](skills/dump-chat-history/) | exporting original conversations from selected harnesses and dates as a faithful transcript or a topic-titled Typst and PDF field note. |
| [`create-advisor`](skills/create-advisor/) | creating or updating a named advisor profile from a researcher's conversation history. |

### Agentic trigger — `how-to-*`, invoked automatically

| Skill | Use when |
|---|---|
| [`how-to-build-kb`](skills/how-to-build-kb/) | turning a list of picked papers into verified knowledge-base entries — references.bib, INDEX.md, and NOTES.md. |
| [`how-to-download-ref`](skills/how-to-download-ref/) | adding arXiv IDs or DOIs to a knowledge base — fetches metadata, PDFs, and full text, then updates references.bib and INDEX.md. |
| [`how-to-write-ideas-report`](skills/how-to-write-ideas-report/) | writing a proposal-style ideas report from a finished brainstorm-ideas session or a chosen research direction. |
| [`how-to-technical-writing`](skills/how-to-technical-writing/) | writing or polishing scientific prose at the sentence and paragraph level, in a manuscript, report, or review. |
| [`how-to-review-figure`](skills/how-to-review-figure/) | judging the visual design of a figure, plot, or diagram against a scientific-plot rubric. |
| [`how-to-flow`](skills/how-to-flow/) | one hard, testable goal resists a direct solution and needs an autonomous decide–simulate–learn–backjump search. |
| [`how-to-analyze-dialog`](skills/how-to-analyze-dialog/) | classifying exported research conversations by topic and analyzing their prompting patterns across six academic dimensions. |

## Workflow and Typst Outputs

A typical research arc runs `/survey` to map prior art → `/brainstorm-ideas` with an optional [advisor subagent](advisors/) → `/how-to-write-ideas-report` for a two-column quantitative proposal → `/autoresearch` to execute validator-scored attempt loops → `/write-paper`, `/review-paper`, and `/write-slides`.

- **Typst starters and vector plots.** Reports compile directly to clean vector PDFs without HTML clutter:
  - [`skills/survey/template.typ`](skills/survey/template.typ) — single-column technical review with repeating-header comparison and open-problem tables.
  - [`skills/how-to-write-ideas-report/template.typ`](skills/how-to-write-ideas-report/template.typ) — two-column research proposal with `PAPER` / `MODEL` / `ESTIMATE` provenance tags, CeTZ working-window figure, and `Go` / `Hope` / `Pivot` minimum viable experiment, paired with compiled CeTZ and `cetz-plot` recipes in [`typst-samples.typ`](skills/how-to-write-ideas-report/references/typst-samples.typ).
  - [`skills/autoresearch/template.typ`](skills/autoresearch/template.typ) — living campaign status report (`docs/status_report.typ` → `docs/status_report.pdf`) with `cetz-plot` score trajectories and gate ratios, cumulative root-cause lessons and dead-end blacklist, and latest-cycle badges (`NEW`, `UPDATED`, `NEW PASS`), while Markdown stays strictly single-run in `.worktrees/attempt-NNN/LOG.md`.
  - [`skills/dump-chat-history/assets/report.typ`](skills/dump-chat-history/assets/report.typ) — verbatim transcript and topic-titled Typst field note across Claude Code, `agy`, Codex, pi, OpenCode, and other harnesses (research classification stays a separate `/how-to-analyze-dialog` step; `/create-advisor` chains both).
  - **Slides** — `write-slides` initializes from the latest `@preview/sci-brain-slides` release on Typst Universe ([GiggleLiu/sci-brain-slides](https://github.com/GiggleLiu/sci-brain-slides)) with no local template checkout needed.
- **Cycle notifications.** Autoresearch supports an optional [cycle completion hook](skills/autoresearch/references/cycle-end-hook.md) (`cycle_end_hook: sound` or a custom command in `research/STATE.md`, disabled by default).

## Where Things Are Saved

```
<project>/
  .knowledge/
    references.bib      verified BibTeX — canonical citation source
    INDEX.md            auto-generated table of contents
    NOTES.md            curated sub-themes, open problems, bottlenecks
    <id>_<slug>.md      full-text papers rendered to Markdown
    .raw/               original PDFs, metadata, and optional sources (gitignored)
    .figures/           extracted figures (gitignored)
  articles/             survey reviews, two-column proposals, manuscripts, and reviews
  docs/
    discussion/         timestamped brainstorm logs and user-profile.md
    status_report.typ   living autoresearch campaign report (+ status_report.pdf)
    chat-history/       verbatim conversation exports (+ docs/dialog/analysis/ when classified)
  research/             autoresearch STATE.md, INSIGHTS.md, CATALOG.md, and sealed validator
  .worktrees/           isolated attempt-NNN/ worktrees with single-run LOG.md and report.json
```

- **Advisor library** — `advisors/<slug>/profile.md` plus each advisor's private `advisors/<slug>/.knowledge/` literature cache in the plugin checkout.

## Want to Become an Advisor?

If you use Claude Code, Antigravity (`agy`), Codex, or another supported harness for research conversations and want your thinking style captured as a reusable advisor profile, tell your agent:

```
clone https://github.com/QuantumBFS/sci-brain,
invoke create-advisor skill in the cloned repo to create my profile,
then submit a pr,
include all relevant chat history, interview output and the generated profile.
```

The process is interactive: you confirm every logic jump one by one, review `advisors/<slug>/profile.md` (which never embeds verbatim private transcripts), and decide separately whether to publish any raw dialog data.

## Upgrading

> ⚠️ **Breaking change in v0.5.** Skills are renamed by trigger kind. Update slash commands:

| Previous command | Current entry point |
|------------------|---------------------|
| `/download-ref` | `/how-to-download-ref` |
| `/conversation-dump` | `/dump-chat-history` → `/how-to-analyze-dialog` |
| `/how-to-dump-dialog` | `/dump-chat-history` for export; `/how-to-analyze-dialog` for research classification |
| `/figure-taste` | `/how-to-review-figure` |
| `/flow` | `/how-to-flow` |
| `/paper-writer` | `/write-paper` |
| `/paper-reviewer` | `/review-paper` |
| `/slide-writer` | `/write-slides` |
| `/incarnate` | `/create-advisor` |
| `/survey` (KB-building step) | `/how-to-build-kb`, invoked by `/survey` |
| `/brainstorm-ideas` (report mode) | `/how-to-write-ideas-report`, invoked by `/brainstorm-ideas` |

> ⚠️ **Breaking change in v0.3.** Knowledge bases moved from per-topic registries (`~/.claude/survey/<topic>/` with `summary.md` + `references.bib`) to one `<project>/.knowledge/` per project, with `references.bib` living *inside* the KB. The `fetch-papers` skill was folded into `/how-to-download-ref --from-bib`. See [`docs/kb-migration.md`](./docs/kb-migration.md) for `mv` commands.

Four internal stages became modes of their goal-level skill in v0.3:

| Previous command | Current entry point |
|------------------|---------------------|
| `/survey-writer` | `/survey` in Survey Report mode |
| `/idea-writer` | `/how-to-write-ideas-report` |
| `/import-dialog` | `/create-advisor` with Markdown dialog input |
| `/soul-extraction` | `/create-advisor` in analysis-only mode |

## Contributors

**Initiators**: [Lei Wang](https://github.com/wangleiphy) and [Jin-Guo Liu](https://github.com/GiggleLiu)

## License

MIT. Feel free to adapt from the current codebase, BUT please acknowledge this package properly, thank you.
