---
name: how-to-download-ref
description: Agentic trigger. Use when adding arXiv IDs or DOIs to a knowledge base — fetches metadata, PDFs, and full text, then updates references.bib and INDEX.md.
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

# how-to-download-ref

Add one or many arXiv IDs (strip `vN` suffixes) or DOIs to a knowledge base, or bulk-populate full text with `--from-bib`. Not for arbitrary GitHub repos or web pages.

## Setup and file ownership

Helpers run under `python3`; rendering uses `pymupdf4llm` (check `python3 -c "import pymupdf4llm"`), APS JATS uses `pandoc`, and the SciHub fallback (`scihub_download.py`) uses `playwright`. Install/fallback details: [dependencies.md](references/dependencies.md).

This skill owns `$KB/.raw/` and `$KB/.figures/` (keep both gitignored), rendered `$KB/<id>_<slug>.md` (preserving human frontmatter `note`, `tags`, `rating`), `$KB/INDEX.md`, and appends to `$KB/references.bib`. It **never touches** `$KB/NOTES.md` (owned by `survey`, `know-me-better`, and humans). The canonical bib is `$KB/references.bib` — beside `INDEX.md` and `NOTES.md` (the old `$(dirname $KB)/ref.bib` project-root path is retired).

## Workflow

### 1. Resolve KB and check cache-restore shortcut

Use `--kb <abs-path>` if passed by a caller, `--advisor <slug>` for advisor flows (`resolve_kb.py --advisor <slug>`), or resolve the project KB first:

```sh
KB=$(python3 "$DOWNLOAD_REF_DIR/helpers/resolve_kb.py")
[ -n "$KB" ] || exit 1  # ask the user where the KB should live if unresolvable (exit 2)
```

For restoring `.raw/` or `.figures/` on a fresh clone without altering tracked Markdown, `INDEX.md`, or `references.bib`, run `python3 "$DOWNLOAD_REF_DIR/helpers/kb_sync.py" --kb "$KB"` ([maintenance.md](references/maintenance.md)) and stop.

### 2. Skip identities already present

```sh
python3 "$DOWNLOAD_REF_DIR/helpers/kb_identity.py" --kb "$KB" --arxiv 1806.08734
python3 "$DOWNLOAD_REF_DIR/helpers/kb_identity.py" --kb "$KB" --doi 10.1103/PhysRevLett.130.036401
```

Exit `0` = present (cross-checked across DOI and arXiv; existing entries still acquire missing PDFs/full text through their existing namespace without duplicating — pass `--allow-duplicate` only to force a separate copy), `1` = missing, `2` = invalid input or operational error.

### 3. Build a temporary manifest

Allocate a fresh manifest file before either branch: `REF_MANIFEST=$(mktemp "${TMPDIR:-/tmp}/sci-brain-refs.XXXXXX")`.

- **3a. Single-shot IDs:** write `{"arxiv": ["1806.08734"], "doi": []}` to `"$REF_MANIFEST"`.
- **3b. Bulk `--from-bib`:** `python3 "$DOWNLOAD_REF_DIR/helpers/bibtex_to_manifest.py" "$KB/references.bib" > "$REF_MANIFEST"`. If bulk scope is ambiguous on a large bibliography, ask whether to render **(a)** all entries, **(b)** keys under a named `NOTES.md` heading, or **(c)** specific IDs, and filter `"$REF_MANIFEST"` down to the approved subset before Step 4.

### 4. Fetch metadata, PDFs, and optional LaTeX sources

Unless the user or calling skill already specified, ask once per run whether to fetch **PDF only (default)** or **also fetch arXiv LaTeX sources** (`--download-arxiv-source` here + `--tex-source` in Step 5):

```sh
python3 "$DOWNLOAD_REF_DIR/helpers/fetch_metadata.py" \
  --kb "$KB" --manifest "$REF_MANIFEST" --download-arxiv-pdfs
```

Falls back across cached JSON -> Semantic Scholar -> arXiv API / Crossref, open-access PDFs -> arXiv preprints -> automatic APS (`10.1103/*`) JATS XML (and Unpaywall when `SCIBRAIN_CONTACT_EMAIL` / `--email` is set). For APS `--bagit`, `import_pdfs.py` chemistry misses, or `scihub_download.py` DOI misses, read only the needed section of [acquisition.md](references/acquisition.md).

### 5. Render full text to Markdown

```sh
python3 "$DOWNLOAD_REF_DIR/helpers/render.py" --kb "$KB"
```

Add `--tex-source` when LaTeX sources were requested; pass `--only-missing` only when adding brand-new unrendered IDs (it skips any `.md` >= 500 bytes, including abstract-only entries created by `how-to-build-kb`). For math-heavy two-column PDFs lacking JATS or LaTeX, run `mineru_parse.py --kb "$KB" --only <id>` + `render.py --kb "$KB" --mineru` to parse via the remote MinerU API (**always scope with `--only <id>` unless bulk parsing was approved, and confirm with the user before uploading paywalled DOI PDFs** to a third-party service; see [dependencies.md](references/dependencies.md#mineru)).

**Body priority:** `JATS > LaTeX (--tex-source) > MinerU (--mineru) > PDF`. Without `--tex-source` or `--mineru`, PDFs are used even if `.tex` or `.mineru.md` caches exist.

### 6. Propose and append BibTeX (single-shot only)

Skip Step 6 entirely in bulk `--from-bib` mode (3b), where entries already exist in `references.bib`. In single-shot mode (3a) without caller-supplied keys, run `propose` and confirm the cite key with the user (accept, custom key, or skip); skip confirmation when a caller already passed verified keys:

```sh
python3 "$DOWNLOAD_REF_DIR/helpers/append_bibtex.py" propose --kb "$KB" --id 1806.08734 --type arxiv --bib "$KB/references.bib"
python3 "$DOWNLOAD_REF_DIR/helpers/append_bibtex.py" append  --kb "$KB" --id 1806.08734 --type arxiv --key rahaman_2018_spectral --bib "$KB/references.bib"
```

### 7. Regenerate `INDEX.md` and run `kb_doctor.py`

Keep `--title` and `--source-note` byte-identical across runs on an existing KB to avoid noisy diffs, then verify offline consistency before cleaning up `"$REF_MANIFEST"`:

```sh
python3 "$DOWNLOAD_REF_DIR/helpers/index.py" --kb "$KB" --title "<slug> — references" --source-note "Reading list and full-text harness."
python3 "$DOWNLOAD_REF_DIR/helpers/kb_doctor.py" --kb "$KB"; doctor_rc=$?
rm -f "$REF_MANIFEST"
[ "$doctor_rc" -eq 0 ]
```

Use `--fix` on `kb_doctor.py` only for `INDEX.md` drift; consult [troubleshooting.md](references/troubleshooting.md) on unexpected findings. Report new cite keys, rendered `.md` paths, `full_text` mode (`jats`, `latex`, `mineru`, `yes`, or `no`), and any misses, then return to any calling workflow.
