---
name: review-paper
description: User trigger. Use when reviewing, commenting on, or fact-checking an existing manuscript, including its references.
---

## Installed resources

Keep the working directory at the user's project. Resolve this `SKILL.md` with `Path(path).resolve()` to locate `references/` beside it, and locate `how-to-download-ref` from the installed skill catalog as `DOWNLOAD_REF_DIR` when verifying `.bib` files.

# Paper Reviewer

Read the whole manuscript, bibliography, and figures directly, then deliver a concise, single-pass, read-only review answering four questions, opening each section with a calibrated `0` to `5` score (`0` = flawed, `3` = sound core with notable gaps, `5` = publication-ready):

1. **Value and framing.** Does the work have real-world impact or stand on a credible path toward it, or deepen human understanding of nature? Do the abstract and main figure, when one exists, accurately highlight the contributions?
2. **Correctness and reproducibility.** Does the manuscript contain factual errors, citation issues, terms not introduced properly, or terms defined before use? Verify references via `"$DOWNLOAD_REF_DIR/helpers/verify_bib.py"`, CrossRef, or Semantic Scholar rather than memory. Is the work reproducible?
3. **Evidence strength.** Is the data strong enough to support the main claimed contributions?
4. **Writing and AI signatures.** Is the writing good enough, or does the manuscript contain heavy AI-use signatures in its wording or figures?

When asked for a formatted report, copy [template.typ](template.typ) beside the manuscript as `review-YYYY-MM-DD.typ`, fill the overall and four-section `0` to `5` scorecard, verification audit table, and priority actions, compile `review-YYYY-MM-DD.pdf`, and verify the rendered PDF fits on one page. Load [references/deep-edit.md](references/deep-edit.md) only when the user explicitly asks for line-by-line editing, `latexdiff` rewrites, or journal-limit checks.
