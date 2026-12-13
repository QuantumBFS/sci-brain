# Repository Guide

This is the canonical project guide for agents working in this repository. Claude Code reads it directly; `AGENTS.md` routes Antigravity (`agy`), Codex, OpenCode, and pi here so the project description stays in one place.

## Project Overview

sci-brain is a skill-based plugin for AI coding assistants (Claude Code, Antigravity / `agy`, Codex, OpenCode, pi) that provides structured literature, ideation, writing, review, and autonomous-research workflows. It is not a traditional application — its main product is the set of `SKILL.md` interaction protocols and their supporting scripts and references.

## Working on skills

The 16 skills in `skills/` are listed with their trigger descriptions in
[README.md](README.md). Load only the entry point and supporting resources needed
for the current task. Public names match their containing directory.

- User entry points: **brainstorm-ideas**, **survey**, **write-paper**,
  **review-paper**, **write-slides**, **autoresearch**, **know-me-better**,
  **create-advisor**, **dump-chat-history**.
- Supporting workflows: **how-to-build-kb**, **how-to-download-ref**,
  **how-to-analyze-dialog**, **how-to-flow**, **how-to-review-figure**,
  **how-to-technical-writing**, **how-to-write-ideas-report**.

Each description is one sentence starting with `User trigger. Use when …` or,
for `how-to-*` skills, `Agentic trigger. Use when …`. `scripts/validate_skills.py`
enforces the prefix; `tests/test_repository_consistency.py` enforces `how-to-*` ⇔
agentic and keeps the README tables identical to the descriptions. When moving
resources, keep public names stable and each skill installable on its own.

**autoresearch** routes topics → db → validator → run from `research/STATE.md`.
Its user-confirmed acceptance gates, attempt budgets, and sealed holdout are
research invariants. Status questions are read-only. Single-run Markdown logs
live in `.worktrees/attempt-NNN/LOG.md`, while each cycle updates one living
Typst status report at `docs/status_report.typ` (`skills/autoresearch/template.typ`,
with `cetz-plot` figures) compiled to `docs/status_report.pdf`. A tidy-up
(`references/tidy-up.md`, `helpers/tidy_attempts.py`) packs attempts into
their branches and writes `research/ATTEMPTS.md` without ending the campaign.

**brainstorm-ideas** keeps the main mentor and a selected advisor as separate
roles. Advisor profiles and literature live in `advisors/<slug>/`; the selected
advisor uses a subagent. No advisor is required for ordinary brainstorming.

## Shared data contracts

**Knowledge base layout** (used by every skill that touches papers):

```
<project>/
  .knowledge/
    references.bib              # cite-key namespace for this KB (how-to-download-ref appends here)
    INDEX.md                    # auto-regenerated table of contents (how-to-download-ref/helpers/index.py)
    NOTES.md                    # human-curated: sub-themes, open problems, bottlenecks
    .raw/{arxiv,doi}/<id>.{json,pdf}
    .figures/{arxiv__<id>,doi__<safe>}/...
    <id>_<slug>.md              # rendered papers at root, with YAML frontmatter

advisors/<slug>/
  profile.md                    # thinking style (committed)
  .knowledge/                   # same shape as project KB; text tracked, .raw/.figures gitignored
    references.bib              # advisor's private BibTeX namespace (created on first append)
    INDEX.md
    NOTES.md
    .raw/...
    .figures/...
    <id>_<slug>.md
```

The canonical bib is `$KB/references.bib` — inside the KB, beside `INDEX.md`/`NOTES.md`. (Pre-0.3 notes placed it at the project root as `ref.bib`; that path is retired. To share with project LaTeX or Typst, point `\addbibresource` at `.knowledge/references.bib` or copy it beside the `.typ` document so Typst stays within its document root.)

`how-to-download-ref` owns `INDEX.md`, `references.bib` (via append), `.raw/`, `.figures/`, and the rendered `<id>_<slug>.md` files. `survey` / `know-me-better` / humans own `NOTES.md`.

Acquisition checks DOI/arXiv identity across namespaces, falls back from Semantic Scholar to Crossref for DOI metadata, and optionally uses Unpaywall for PDFs when `SCIBRAIN_CONTACT_EMAIL` is set. Rendered frontmatter `note`, `tags`, and `rating` are human-owned and survive re-renders. `how-to-download-ref/helpers/kb_sync.py` restores clone-local caches without changing tracked text; `kb_doctor.py` checks KB consistency offline and can repair only INDEX.md with `--fix`. Full-text values include `jats`, `latex`, `mineru`, `yes`, and `no`.

Each SKILL.md defines installed-resource resolution. Run helpers by their absolute installed paths while keeping the working directory at the user's project. Shared writing resources live inside the installable `how-to-write-ideas-report/references/` directory (`writing-workflow.md`: context loading, citations, output mechanics); the shared prose rules are the `how-to-technical-writing` skill itself.

**Advisor library** (`advisors/`): Named advisor profiles generated by `create-advisor`. Each profile captures cognitive patterns, attention patterns, reasoning strengths, and conversation dynamics, and may include publication-source links. The brainstorm-ideas skill launches a selected advisor as a subagent and loads their `advisors/<slug>/.knowledge/` literature during brainstorming.

**BibTeX lookup chain** (never from memory): CrossRef API → Semantic Scholar API → MCP servers → web fetch fallback

## Legacy KB migration

For a requested migration from the pre-0.3 registry layout, read
[docs/kb-migration.md](docs/kb-migration.md). Ordinary skill use does not require
that migration guide.

## Installation

- **Claude Code:** `/plugin marketplace add QuantumBFS/sci-brain`
- **Antigravity (`agy`):** Clone → `agy plugin install ~/.gemini/sci-brain`, or symlink skills into `~/.gemini/config/skills/` or `~/.agents/skills/` (see `.agy/INSTALL.md`)
- **Codex:** Clone → symlink each skill directory into `~/.agents/skills/` (see `.codex/INSTALL.md`)
- **OpenCode:** Clone → symlink each skill directory into `~/.config/opencode/skills/` (see `.opencode/INSTALL.md`)
- **pi:** `pi install npm:sci-brain`, or clone → symlink each skill directory into `~/.agents/skills/` (see `.pi/INSTALL.md`)

## Key Files

- `.claude-plugin/plugin.json` / `.claude-plugin/marketplace.json` — Plugin metadata for Claude Code marketplace
- `.antigravity-plugin/plugin.json` — Native plugin manifest for Google Antigravity (`agy` CLI, IDE, and App)
- `package.json` — npm/pi package metadata; matching `v<version>` release tags publish through `.github/workflows/publish.yml` after all three manifest versions are validated as synchronized
- `AGENTS.md` / `CLAUDE.md` — Agent entry point and canonical repository guide
- `skills/*/SKILL.md` — Skill entry points; supporting scripts and references live beside them
- `scripts/validate_skills.py` — Validates every `skills/*/SKILL.md` frontmatter against the Agent Skills spec; run by `.github/workflows/ci.yml` together with `pytest -q`
- `tests/` — Structural and helper tests; run with `pytest -q`
