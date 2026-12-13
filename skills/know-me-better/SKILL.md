---
name: know-me-better
description: User trigger. Use when you want the agent to learn your research style from your papers (Zotero, PDF folder, or Google Scholar) so it speaks your language.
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

# Know Me Better

Index a researcher's paper collection into the canonical knowledge base (`<project>/.knowledge/` standalone, or `advisors/<slug>/.knowledge/` when called from `create-advisor`) so downstream skills speak their technical vocabulary.

## 1. Resolve target KB and source

Skip asking for any detail the user or calling skill already supplied; otherwise ask whose papers to index (blank = user's own) and which source to use: **(a) Zotero library** (own collection only), **(b) Local PDF folder**, or **(c) Google Scholar / ORCID / DBLP profile**.

```sh
# Standalone (project KB) vs advisor flow:
KB=$(python3 "$DOWNLOAD_REF_DIR/helpers/resolve_kb.py")
# or: KB=$(python3 "$DOWNLOAD_REF_DIR/helpers/resolve_kb.py" --advisor <slug>)
[ -n "$KB" ] || exit 1  # ask the user for an explicit project path before touching disk
mkdir -p "$KB/.raw/arxiv" "$KB/.raw/doi"
```

## 2. Extract paper metadata

- **Zotero:** locate `zotero.sqlite` (`~/Zotero/`, `~/Library/Application Support/Zotero/`, `~/snap/zotero-snap/common/Zotero/`, or ask if custom) and run the bundled parser into a **fresh temporary scratch directory** (never directly into `$KB`):
  ```bash
  ZOTERO_TMP=$(mktemp -d "${TMPDIR:-/tmp}/zotero-export.XXXXXX")
  python3 <skill-base-dir>/parse_zotero.py <path-to-zotero.sqlite> "$ZOTERO_TMP"
  ```
  Offer domain-keyword reclassification if the printed topic distribution misses the researcher's field; recover missing abstracts/DOIs from attached PDFs under `<zotero-dir>/storage/<key>/` when needed; remove `"$ZOTERO_TMP"` after Step 3.
- **PDF folder:** extract title, authors, year, abstract, and DOI/arXiv ID from each PDF.
- **Google Scholar:** extract titles, years, and DOIs via web lookup. If Scholar blocks automated access with a CAPTCHA or rate limit, stop immediately and ask the user for a manual Scholar BibTeX export, an ORCID/DBLP URL, or a local PDF folder.

## 3. Populate `$KB` (`references.bib`, `INDEX.md`, `NOTES.md`)

1. **`.raw/` metadata and abstract render.** Write each paper with a valid DOI or arXiv ID to `$KB/.raw/{arxiv,doi}/<id>.json` (`/` -> `-` for DOIs) matching `fetch_metadata.py`'s schema (`title`, `authors`, `year`, `venue`, `abstract`, `externalIds`, `citationStyles`, `openAccessPdf`), skip entries lacking both identifiers (listing them for the user), and run `python3 "$DOWNLOAD_REF_DIR/helpers/render.py" --kb "$KB" --only-missing` so `index.py` indexes abstract-backed Markdown entries.
2. **Auto-append BibTeX** (auto-accept keys at collection scale):
   ```sh
   KEY=$(python3 "$DOWNLOAD_REF_DIR/helpers/append_bibtex.py" propose \
           --kb "$KB" --id "$ID" --type "$TYPE" --bib "$KB/references.bib" \
         | python3 -c 'import sys,json; print(json.load(sys.stdin)["proposed_key"])')
   python3 "$DOWNLOAD_REF_DIR/helpers/append_bibtex.py" append \
     --kb "$KB" --id "$ID" --type "$TYPE" --key "$KEY" --bib "$KB/references.bib"
   ```
3. **Regenerate `INDEX.md`:**
   ```sh
   python3 "$DOWNLOAD_REF_DIR/helpers/index.py" \
     --kb "$KB" \
     --title "<advisor-slug or 'project'> — researcher index" \
     --source-note "Built by /know-me-better on $(date -u +%Y-%m-%d)."
   ```
4. **Write or extend `$KB/NOTES.md`** (preserving existing notes): researcher profile, sub-theme clusters citing `[@<cite-key>]`, and temporal research arc.

## 4. Next-step gate (human decision before bulk downloads)

Full-text PDFs are not fetched yet. Ask whether to **(a)** bulk-fetch and render all PDFs via `how-to-download-ref --from-bib $KB/references.bib --kb $KB`, **(b)** add specific IDs via `how-to-download-ref`, **(c)** move straight into `brainstorm-ideas`, or **(d)** stop here.
