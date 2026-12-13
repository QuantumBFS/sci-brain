---
name: how-to-build-kb
description: Agentic trigger. Use when turning a list of picked papers into verified knowledge-base entries — references.bib, INDEX.md, and NOTES.md.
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

# Build a knowledge base from picked papers

Non-interactive. Takes caller-selected papers (titles, any known DOIs/arXiv IDs, one-line notes, sub-themes) from `survey`, `know-me-better`, or `autoresearch`, verifies metadata against authoritative sources (**never invent BibTeX from memory**), and updates the target KB.

## 1. Resolve target KB

```sh
KB=$(python3 "$DOWNLOAD_REF_DIR/helpers/resolve_kb.py")
# Advisor override: KB=$(python3 "$DOWNLOAD_REF_DIR/helpers/resolve_kb.py" --advisor <slug>)
[ -n "$KB" ] || exit 1  # ask the user for an explicit project path before touching disk
mkdir -p "$KB/.raw/arxiv" "$KB/.raw/doi"
```

When extending an existing KB, skip papers already matched in `$KB/references.bib` (by DOI, arXiv ID, or exact normalized title) or by `kb_identity.py`.

## 2. Verify and cache metadata in `.raw/`, then render abstracts

Split picked papers into **ID-known** (DOI or arXiv ID present) and **ID-unknown**:

- **ID-known batch lookup:** allocate `REF_MANIFEST=$(mktemp "${TMPDIR:-/tmp}/sci-brain-refs.XXXXXX")`, write `{"arxiv": [...], "doi": [...]}` (using an arXiv MCP `export_papers(..., format="bibtex", include_abstract=True)` fast path first when available and removing exported IDs from the pending batch after checking `kb_identity.py`), and run:
  ```sh
  python3 "$DOWNLOAD_REF_DIR/helpers/fetch_metadata.py" --kb "$KB" --manifest "$REF_MANIFEST"
  rm -f "$REF_MANIFEST"
  ```
- **ID-unknown title lookup:** resolve via Semantic Scholar, CrossRef, scholarly MCP, or publisher page, check `kb_identity.py` to prevent duplicate namespaces, and save `$KB/.raw/{arxiv,doi}/<id>.json` in the same schema as `fetch_metadata.py`.

After both branches write `.raw/` metadata, render abstract-backed Markdown records for new entries:

```sh
python3 "$DOWNLOAD_REF_DIR/helpers/render.py" --kb "$KB" --only-missing
```

## 3. Append BibTeX, regenerate `INDEX.md`, and update `NOTES.md`

Auto-accept proposed keys at KB scale (`append_bibtex.py` deduplicates against `--bib` automatically), rebuild `INDEX.md`, and write or extend `$KB/NOTES.md` (preserving existing human notes):

```sh
KEY=$(python3 "$DOWNLOAD_REF_DIR/helpers/append_bibtex.py" propose \
        --kb "$KB" --id "$ID" --type "$TYPE" --bib "$KB/references.bib" \
      | python3 -c 'import sys,json; print(json.load(sys.stdin)["proposed_key"])')
python3 "$DOWNLOAD_REF_DIR/helpers/append_bibtex.py" append \
  --kb "$KB" --id "$ID" --type "$TYPE" --key "$KEY" --bib "$KB/references.bib"

python3 "$DOWNLOAD_REF_DIR/helpers/index.py" \
  --kb "$KB" --title "<topic-slug> — references" \
  --source-note "Built by how-to-build-kb on $(date -u +%Y-%m-%d)."
```

Structure `$KB/NOTES.md` around **Field landscape** (sub-theme clusters citing `[@<cite-key>]`, active groups, temporal trends), **Key open problems**, and **Key bottlenecks**.
