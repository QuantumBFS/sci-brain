"""Grep-based structural tests for the rewritten SKILL.md files.

These don't validate prose quality — they verify the rewrites actually
landed (presence of new layout markers, absence of old layout markers).
"""
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
SKILLS = ROOT / "skills"


def _read(skill: str) -> str:
    return (SKILLS / skill / "SKILL.md").read_text()


def _read_ref(skill: str, rel: str) -> str:
    return (SKILLS / skill / rel).read_text()


# ---- how-to-download-ref ----

def test_download_ref_targets_dot_knowledge():
    text = _read("how-to-download-ref")
    assert "<project>/.knowledge" in text or "$KB" in text
    # No more references to <registry-root>/<slug>/
    assert "<registry-root>" not in text
    assert "$KB/references.bib" in text
    assert "summary.md" not in text  # superseded by NOTES.md + INDEX.md


def test_download_ref_writes_index_md_via_helper():
    text = _read("how-to-download-ref")
    assert "INDEX.md" in text
    assert "index.py" in text


def test_download_ref_appends_to_canonical_bib_inside_kb():
    text = _read("how-to-download-ref")
    assert "The canonical bib is `$KB/references.bib`" in text
    assert "project-root path is retired" in text


def test_download_ref_has_scihub_fallback_step():
    text = _read("how-to-download-ref")
    assert "sci-hub-server" in text.lower() or "scihub" in text.lower()


def test_download_ref_supports_from_bib_mode():
    text = _read("how-to-download-ref")
    assert "--from-bib" in text
    assert "bibtex_to_manifest.py" in text


def test_download_ref_mentions_notes_md_belongs_to_humans():
    text = _read("how-to-download-ref")
    assert "NOTES.md" in text


def test_download_ref_uses_vendored_helpers_path():
    text = _read("how-to-download-ref")
    # Operational helpers should be invoked from skills/how-to-download-ref/helpers/.
    for helper in ("fetch_metadata.py", "render.py", "index.py", "append_bibtex.py"):
        assert helper in text
    # No more cross-skill reference into fetch-papers/helpers/
    assert "fetch-papers/helpers" not in text


def test_download_ref_uses_resolve_kb():
    text = _read("how-to-download-ref")
    assert "resolve_kb" in text


# ---- survey ----

def test_survey_targets_dot_knowledge():
    text = _read("survey")
    assert ".knowledge" in text
    assert "<registry-root>" not in text
    assert "registry-location picker" not in text.lower()


def test_survey_writes_notes_md_not_summary_md():
    text = _read("survey")
    assert "NOTES.md" in text
    assert "summary.md" not in text


def test_survey_delegates_kb_building():
    text = _read("survey")
    assert "how-to-build-kb" in text
    assert "append_bibtex.py" not in text  # moved to how-to-build-kb


# ---- how-to-build-kb ----

def test_build_kb_uses_dot_raw_json_path():
    text = _read("how-to-build-kb")
    assert ".raw/" in text
    assert "resolve_kb" in text


def test_build_kb_invokes_append_bibtex_for_dedup():
    text = _read("how-to-build-kb")
    assert "append_bibtex.py" in text


def test_build_kb_regenerates_index_and_writes_notes():
    text = _read("how-to-build-kb")
    assert "index.py" in text
    assert "INDEX.md" in text
    assert "NOTES.md" in text
    assert "Step 4" not in text  # no survey-step numbering leaks


def test_survey_no_step_zero_registry_picker():
    text = _read("survey")
    assert "Step 0" not in text
    assert "Where should I store the survey registry" not in text


def test_survey_transition_uses_download_ref_from_bib():
    text = _read("survey")
    assert "how-to-download-ref" in text
    assert "--from-bib" in text


def test_survey_owns_report_mode_and_templates():
    text = _read("survey")
    assert "## Survey Report" in text
    assert "skills/survey/template.typ" in text
    assert (SKILLS / "survey" / "template.typ").exists()
    assert (SKILLS / "survey" / "template.bib").exists()


# ---- know-me-better ----

def test_know_me_better_targets_dot_knowledge():
    text = _read("know-me-better")
    assert ".knowledge" in text
    assert "<registry-root>" not in text


def test_know_me_better_writes_notes_md_not_summary_md():
    text = _read("know-me-better")
    assert "NOTES.md" in text
    assert "summary.md" not in text


def test_know_me_better_writes_dot_raw_json():
    text = _read("know-me-better")
    assert ".raw/" in text


def test_know_me_better_invokes_append_bibtex():
    text = _read("know-me-better")
    assert "append_bibtex.py" in text


def test_know_me_better_regenerates_index():
    text = _read("know-me-better")
    assert "index.py" in text

# ---- brainstorm-ideas ----

def test_brainstorm_ideas_uses_dot_knowledge_paths():
    text = _read("brainstorm-ideas")
    assert "<project>/.knowledge" in text or ".knowledge" in text
    assert "advisors/<slug>/.knowledge" in text
    # Old paths gone
    assert "advisors/<slug>/survey" not in text
    assert ".claude/survey/" not in text
    assert "<registry-root>" not in text


def test_brainstorm_ideas_still_launches_advisor_subagent():
    text = _read("brainstorm-ideas")
    assert "launch a dedicated advisor subagent" in text


def test_brainstorm_ideas_loads_advisor_kb_from_dot_knowledge():
    text = _read("brainstorm-ideas")
    # The advisor's literature comes from .knowledge/, no longer publications.yml
    assert "publications.yml" not in text
    assert "papers/*.md" not in text


def test_brainstorm_ideas_operational_instructions_use_resolved_kb_variables():
    text = _read("brainstorm-ideas")
    assert "Resolve the project KB via `KB=$(python3 \"$DOWNLOAD_REF_DIR/helpers/resolve_kb.py\")`" in text
    assert "ADVISOR_KB=$(python3 \"$DOWNLOAD_REF_DIR/helpers/resolve_kb.py\" --advisor <slug>)" in text
    assert "project knowledge base at `<project>/.knowledge/`" not in text
    assert "Ground ideas in loaded knowledge bases (`<project>/.knowledge/` and `advisors/<slug>/.knowledge/`)" not in text


def test_brainstorm_ideas_delegates_ideas_report():
    text = _read("brainstorm-ideas")
    assert "how-to-write-ideas-report" in text
    assert "Ideas Report Mode" not in text


# ---- how-to-write-ideas-report ----

def test_ideas_report_owns_report_structure():
    text = _read("how-to-write-ideas-report")
    assert "skills/how-to-write-ideas-report/references/writing-workflow.md" in text
    assert "template.typ" in text
    assert (SKILLS / "how-to-write-ideas-report" / "template.typ").exists()
    assert (SKILLS / "how-to-write-ideas-report" / "template.bib").exists()
    assert "Minimum Viable Experiment" in text
    assert "Pivot Signal" in text

# ---- create-advisor ----

def test_incarnate_targets_advisor_dot_knowledge():
    text = _read("create-advisor")
    assert "advisors/<slug>/.knowledge" in text or "advisors/<name>/.knowledge" in text
    assert "advisors/<slug>/survey" not in text


def test_incarnate_keeps_profile_md_unchanged():
    text = _read("create-advisor")
    assert "profile.md" in text
    assert "Never embed verbatim raw conversation transcripts" in text


def test_incarnate_invokes_know_me_better_or_download_ref():
    text = _read("create-advisor")
    # The advisor KB is populated by /know-me-better or /how-to-download-ref
    assert "know-me-better" in text or "how-to-download-ref" in text


def test_advisor_delegates_export_and_analysis_before_pattern_extraction():
    text = _read("create-advisor")
    assert "dump-chat-history" in text
    assert "how-to-analyze-dialog" in text
    assert "persist the enriched JSON reports" in text
    assert "### Conversation Pattern Extraction" in text
    assert "thinking-pattern.md" in text
    assert "master-thinking.md" in text


# ---- review-paper ----

def test_paper_reviewer_has_frontmatter():
    text = _read("review-paper")
    assert "name: review-paper" in text
    assert "description:" in text


def test_paper_reviewer_mentions_verification_chain():
    # Never invent BibTeX; use verify_bib.py and the lookup chain.
    text = _read("review-paper")
    assert "verify_bib.py" in text
    assert "CrossRef" in text
    assert "Semantic Scholar" in text


def test_paper_reviewer_defaults_to_minimalist_readonly_with_opt_in_deep_edit():
    text = _read("review-paper")
    low = text.lower()
    assert "read-only" in low
    assert "single-pass" in low
    assert "how-to-review-figure" not in text
    assert "[template.typ](template.typ)" in text
    assert (SKILLS / "review-paper" / "template.typ").is_file()
    assert "0" in text and "5" in text and "score" in low
    assert "[references/deep-edit.md](references/deep-edit.md)" in text


def test_download_ref_default_render_upgrades_abstract_only_entries(tmp_path):
    import subprocess
    import sys

    dl_text = _read("how-to-download-ref")
    assert 'render.py" --kb "$KB"\n' in dl_text
    assert "REF_MANIFEST=$(mktemp" in dl_text
    assert "--only <id>" in dl_text

    # Verify abstract-only (>500B) -> LaTeX full-text upgrade via default render command.
    kb = tmp_path / ".knowledge"
    (kb / ".raw" / "arxiv").mkdir(parents=True)
    meta = {
        "title": "Spectral Bias in Neural Networks",
        "authors": [{"name": "Nasim Rahaman"}],
        "year": 2019,
        "venue": "ICML",
        "abstract": " ".join(["Abstract sentence providing more than five hundred bytes of metadata."] * 10),
        "externalIds": {"ArXiv": "1806.08734"},
    }
    (kb / ".raw" / "arxiv" / "1806.08734.json").write_text(__import__("json").dumps(meta))
    render_py = SKILLS / "how-to-download-ref" / "helpers" / "render.py"
    subprocess.run([sys.executable, str(render_py), "--kb", str(kb), "--only-missing"], check=True)
    md_files = list(kb.glob("1806.08734_*.md"))
    assert len(md_files) == 1 and md_files[0].stat().st_size > 500
    assert "full_text: no" in md_files[0].read_text()

    tex_file = kb / ".raw" / "arxiv" / "1806.08734.tex"
    tex_file.write_text(
        r"\section{Introduction} Full LaTeX body sentinel with more than one hundred bytes of extracted arXiv source content so render upgrades cleanly."
    )
    # --only-missing skips >500B abstract-only files, whereas the default command upgrades them:
    subprocess.run([sys.executable, str(render_py), "--kb", str(kb), "--tex-source", "--only-missing"], check=True)
    assert "full_text: no" in md_files[0].read_text()

    subprocess.run([sys.executable, str(render_py), "--kb", str(kb), "--tex-source"], check=True)
    upgraded = md_files[0].read_text()
    assert "full_text: latex" in upgraded
    assert "Full LaTeX body sentinel" in upgraded


def test_paper_reviewer_covers_four_minimalist_questions():
    low = _read("review-paper").lower()
    assert "real-world impact" in low
    assert "understanding of nature" in low
    assert "abstract" in low and "main figure" in low
    assert "factual errors" in low and "citation issues" in low
    assert "not introduced properly" in low and "defined before use" in low
    assert "reproducible" in low
    assert "data strong enough" in low
    assert "writing" in low and "ai-use signatures" in low and "wording" in low and "figures" in low


def test_paper_reviewer_repairs_refs_via_download_ref():
    # Never invent BibTeX from memory; verify/repair via how-to-download-ref.
    text = _read("review-paper")
    assert "how-to-download-ref" in text


def test_write_and_review_share_the_style_guide():
    guide = "skills/how-to-technical-writing/SKILL.md"
    assert (ROOT / guide).exists()
    assert guide in _read("write-paper")
    assert guide in _read_ref("review-paper", "references/deep-edit.md")


def test_paper_reviewer_does_not_collide_with_writer_description():
    # The trigger must be about reviewing an EXISTING manuscript, distinct
    # from write-paper (drafting) and survey report mode (field assessment).
    text = _read("review-paper")
    front = text.split("---", 2)[1].lower()
    assert "review" in front
    assert "manuscript" in front or "paper" in front


def test_paper_reviewer_deep_edit_preserves_coauthor_guardrails():
    assert not (SKILLS / "review-paper" / "checklist.md").exists()
    deep = _read_ref("review-paper", "references/deep-edit.md")
    low = deep.lower()
    assert "skills/how-to-technical-writing/SKILL.md" in deep
    assert "write-paper" in deep
    assert "skills/how-to-write-ideas-report/references/writing-workflow.md" in deep
    assert "one concept" in low
    assert "before use" in low
    assert "paragraph" in low
    assert "dry" in low or "repetition" in low
    assert "display math" in low or "display equation" in low
    assert "orphan" in low and "figure" in low
    assert "latexdiff" in low
    assert "matches uniquely" in low
    assert "revert" in low
    assert "latexmk" in low or "pdflatex" in low
    assert "typst compile" in low


def test_technical_writing_checklist_points_to_deep_edit_reference():
    checklist = _read_ref("how-to-technical-writing", "checklist.md")
    assert "skills/review-paper/references/deep-edit.md" in checklist
    assert "skills/review-paper/checklist.md" not in checklist


# ---- folded public entry points ----


def test_internal_stages_are_folded_into_goal_level_skills():
    for retired in ("survey-writer", "idea-writer", "import-dialog", "soul-extraction"):
        assert not (SKILLS / retired / "SKILL.md").exists()


# ---- write-slides ----


def test_write_slides_uses_latest_registry_without_pinned_version():
    skill_text = _read("write-slides")
    readme_text = (ROOT / "README.md").read_text()

    assert "typst init @preview/sci-brain-slides slides/my-talk" in skill_text
    assert "latest** published `@preview/sci-brain-slides`" in skill_text
    assert '#import "@preview/sci-brain-slides:<version>": *' in skill_text
    assert "Keep line 1" in skill_text
    for doc_text in (skill_text, readme_text):
        assert re.search(r"@preview/sci-brain-slides:\d", doc_text) is None
        assert re.search(r"sci-brain-slides/blob/v\d", doc_text) is None
    assert re.search(r"\bv\d+\.\d+\.\d+\b", skill_text) is None
    # Typst #import requires a version specifier; forbid a versionless `#import`.
    assert re.search(r"""#import\s+["']@preview/sci-brain-slides["']""", skill_text) is None
