"""Render and diagnostic checks for Typst report templates and sample gallery."""

import json
import re
import shutil
import subprocess
import sys
from pathlib import Path

import pytest


ROOT = Path(__file__).resolve().parents[1]
HISTORY = ROOT / "skills/dump-chat-history/helpers/history.py"
pytestmark = pytest.mark.skipif(
    not shutil.which("typst") or not shutil.which("pdftotext"),
    reason="PDF toolchain not installed",
)

BUNDLED = ["--ignore-system-fonts", "--input", "heading-font=Libertinus Serif"]


def _run_typst_or_skip_missing_preview_pkg(source, pdf, *extra):
    compiled = subprocess.run(
        ["typst", "compile", *BUNDLED, *extra, str(source), str(pdf)],
        capture_output=True,
        text=True,
    )
    if compiled.returncode != 0 and "@preview/cetz" in compiled.stderr and (
        "download" in compiled.stderr.lower()
        or "network" in compiled.stderr.lower()
        or "not found" in compiled.stderr.lower()
    ):
        pytest.skip("CeTZ preview package cache unavailable offline")
    return compiled


def compile_pdf(source, pdf, *extra):
    compiled = _run_typst_or_skip_missing_preview_pkg(source, pdf, *extra)
    assert compiled.returncode == 0, compiled.stderr
    assert "warning:" not in compiled.stderr, compiled.stderr
    return subprocess.check_output(["pdftotext", "-layout", str(pdf), "-"], text=True)


def test_survey_tables_paginate_with_repeated_headers_and_complete_rows(tmp_path):
    for name in ("template.typ", "template.bib"):
        shutil.copy(ROOT / "skills/survey" / name, tmp_path / name)
    source = tmp_path / "template.typ"
    with source.open("a") as stream:
        stream.write('''
#pagebreak()
#problem_table(range(45).map(i => (
  [#i], [Row-#i],
  [Evidence-#i: the result depends on the evaluation protocol and input distribution.],
  [Evaluation team], [Critical],
)))
#pagebreak()
#compare_table(
  (([Method A], [Evidence A]), ([Method B], [Evidence B])),
  columns: (1fr, 2fr), headers: ([Method], [Evidence]),
)
#stage([Custom stage], [Named fill override], fill: rgb("eef3ff"))
#stage([Default stage], [Fill omitted])
''')
    extracted = compile_pdf(source, tmp_path / "report.pdf")
    table_pages = [page for page in extracted.split("\f") if "Row-" in page]
    assert len(table_pages) >= 2
    for page in table_pages:
        for header in ("Problem", "Why it matters", "Who can act", "Urgency"):
            assert header in page
    assert re.findall(r"Row-(\d+)", extracted) == [str(i) for i in range(45)]
    assert re.findall(r"Evidence-(\d+)", extracted) == [str(i) for i in range(45)]
    for text in ("Method A", "Evidence A", "Method B", "Evidence B",
                 "Custom stage", "Named fill override", "Default stage", "Fill omitted"):
        assert text in extracted


@pytest.mark.parametrize("call, message", [
    ("compare_table((([A], [B]),), columns: (1fr, 2fr), headers: ([H1], [H2], [H3]))", "3 headers but 2 columns"),
    ("problem_table((([1], [P], [Why], [Who], [High]), ([2], [P], [Why], [Who])))", "row 2 has 4 cells but the table has 5 columns"),
])
def test_survey_table_shape_mismatch_fails_with_named_location(tmp_path, call, message):
    for name in ("template.typ", "template.bib"):
        shutil.copy(ROOT / "skills/survey" / name, tmp_path / name)
    source = tmp_path / "template.typ"
    with source.open("a") as stream:
        stream.write("\n#" + call + "\n")
    compiled = _run_typst_or_skip_missing_preview_pkg(source, tmp_path / "bad.pdf")
    assert compiled.returncode != 0
    assert message in compiled.stderr


def test_typst_samples_gallery_compiles_cleanly(tmp_path):
    samples = ROOT / "skills/how-to-write-ideas-report/references/typst-samples.typ"
    assert samples.is_file(), "missing typst-samples.typ"
    assert not (ROOT / "skills/how-to-write-ideas-report/references/typst-reference.md").exists()
    source = tmp_path / "typst-samples.typ"
    shutil.copy(samples, source)
    extracted = compile_pdf(source, tmp_path / "samples.pdf")
    for marker in (
        "CeTZ named anchors",
        "Gadget reduction",
        "Dynamical Casida modes",
        "cetz-plot scientific curves",
        "Layout invariant.",
    ):
        assert marker in extracted, marker


def test_ideas_proposal_template_renders_paginates_in_columns_and_swaps_bib(tmp_path):
    for name in ("template.typ", "template.bib"):
        src = ROOT / "skills/how-to-write-ideas-report" / name
        assert src.is_file(), f"missing {src}"
        shutil.copy(src, tmp_path / name)
    source = tmp_path / "template.typ"
    default_text = compile_pdf(source, tmp_path / "proposal.pdf")
    for marker in (
        "Why it is hard.",
        "What is new.",
        "How we rate the risk.",
        "Minimum viable experiment",
        "Go.",
        "Hope.",
        "Pivot.",
        "Where the numbers come from",
        "MODEL",
        "PAPER",
        "ESTIMATE",
    ):
        assert marker in default_text, f"missing {marker!r} in ideas proposal template"

    # Exercise two-column pagination, breakable decision_box, and bibliography swap.
    (tmp_path / "references.bib").write_text(
        "@article{Real2026,\n"
        "  author = {Ada Lovelace},\n"
        "  title = {Verified Proposal Anchor},\n"
        "  journal = {Physical Review X},\n"
        "  year = {2026},\n"
        "  volume = {16},\n"
        "  pages = {011001},\n"
        "}\n"
    )
    body = source.read_text()
    body = body.replace("@Example2024", "@Real2026").replace("@Example2025", "@Real2026")
    long_block = " ".join(f"threshold-step-{i}" for i in range(95))
    inject = f'''
#proposal_table(
  (0.9fr, 1.8fr, auto),
  ([Support], [Evidence], [Source]),
  range(70).map(i => ([Support-#i], [Quantitative check-#i against published baseline.], source_tag("MODEL"))),
)
#decision_box(
  go: [GO-SENTINEL {long_block}],
  hope: [HOPE-SENTINEL {long_block}],
  pivot: [PIVOT-SENTINEL {long_block} END-PIVOT-SENTINEL],
)
#bibliography("references.bib", title: "References", style: "ieee")
'''
    body = body.replace('#bibliography("template.bib", title: "References", style: "ieee")', inject)
    source.write_text(body)
    (tmp_path / "template.bib").unlink()
    extracted = compile_pdf(source, tmp_path / "paginated.pdf")
    support_pages = [page for page in extracted.split("\f") if "Support-" in page]
    assert len(support_pages) >= 2
    for page in support_pages:
        assert "Support" in page and "Evidence" in page
    assert sorted(int(x) for x in re.findall(r"Support-(\d+)", extracted)) == list(range(70))
    assert "END-PIVOT-SENTINEL" in extracted
    assert "Verified Proposal Anchor" in extracted
    assert "Doe" not in extracted


@pytest.mark.parametrize("call, message", [
    (
        "proposal_table((1fr, 2fr), ([H1], [H2], [H3]), (([A], [B]),))",
        "3 headers but 2 columns",
    ),
    (
        "proposal_table((1fr, 2fr), ([H1], [H2]), (([A], [B]), ([OnlyOne],)))",
        "row 2 has 1 cells but the table has 2 columns",
    ),
    (
        'source_tag("MODLE")',
        'source_tag: kind must be "PAPER", "MODEL", or "ESTIMATE"',
    ),
])
def test_ideas_proposal_invalid_inputs_fail_with_named_diagnostic(tmp_path, call, message):
    for name in ("template.typ", "template.bib"):
        shutil.copy(ROOT / "skills/how-to-write-ideas-report" / name, tmp_path / name)
    source = tmp_path / "template.typ"
    with source.open("a") as stream:
        stream.write("\n#" + call + "\n")
    compiled = _run_typst_or_skip_missing_preview_pkg(source, tmp_path / "bad.pdf")
    assert compiled.returncode != 0
    assert message in compiled.stderr


def test_chat_history_pdf_opens_with_first_prompt_and_closes_with_sources(tmp_path):
    def entry(identifier, text, **extra):
        return {"id": identifier, "source": "codex", "session_id": "s1", "timestamp": "2026-09-07T00:00:00+08:00",
                "role": "user", "kind": "prompt", "text": text, "source_id": "S1",
                "provenance": "S1, record " + identifier, **extra}
    data = {
        "title": "A Long Topic Title That Should Not Collide With The Page Number In The Footer",
        "subtitle": "Where the plan changed",
        "window": {"start": "2026-09-03T00:00:00+08:00", "end": "2026-09-10T00:00:00+08:00", "timezone": "Asia/Shanghai"},
        "scope": "SCOPE-SENTINEL synthetic sessions.",
        "coverage": "COVERAGE-SENTINEL fixtures only.",
        "sources": [{"id": "S1", "location": "fixture.jsonl", "note": "Synthetic source."}],
        "entries": [entry("P1", "FIRST-PROMPT-SENTINEL design the site.", phase="Phase 1: Scoping"),
                    entry("P2", "\n".join(f"Line {i:03}" for i in range(120)))],
    }
    source = tmp_path / "source.json"
    source.write_text(json.dumps(data))
    out = tmp_path / "report"
    subprocess.run([sys.executable, str(HISTORY), "render", str(source), "--outdir", str(out)], check=True)
    extracted = compile_pdf(out / "report.typ", out / "report.pdf", "--input", "body-font=Libertinus Serif")
    pages = extracted.split("\f")
    assert len(pages) >= 2
    assert "FIRST-PROMPT-SENTINEL" in pages[0]
    assert "Phase 1: Scoping" in pages[0]
    assert "SCOPE-SENTINEL" not in pages[0] and "COVERAGE-SENTINEL" not in pages[0]
    tail = extracted[extracted.index("Sources and limits"):]
    assert "SCOPE-SENTINEL" in tail and "COVERAGE-SENTINEL" in tail
    assert extracted.rindex("Line 119") < extracted.index("Sources and limits")
    assert re.search(r"Page Number In The Footer\s+1\s*$", pages[0], re.M)


def test_autoresearch_status_template_renders_highlights_and_paginates_gates(tmp_path):
    template = ROOT / "skills/autoresearch/template.typ"
    assert template.is_file(), "missing skills/autoresearch/template.typ"
    source = tmp_path / "status_report.typ"
    shutil.copy(template, source)

    default_text = compile_pdf(source, tmp_path / "default.pdf")
    for marker in (
        "Autoresearch Status Report",
        "The project.",
        "This round.",
        "Scored attempt",
        "Normalized gate ratio",
        "0.68x NEW",
        "NEW PASS",
        "GAP",
        "UPDATED",
        "RECOMMENDED",
    ):
        assert marker in default_text, f"missing {marker!r} in rendered template"
    for dashboard_slop in ("PRIMARY SCORE", "GUARD RESIDUAL", "RUNTIME & HOLDOUT"):
        assert dashboard_slop not in default_text, dashboard_slop

    with source.open("a") as stream:
        stream.write('''
#pagebreak()
#arch_module([Added spectral module], state: "new")[Fresh cycle architecture block.]
#lesson_item([Cycle lesson sentinel], is_new: true, confidence: "confirmed")[
  *Observation.* Score dropped 4x. *Root cause.* Fixed boundary matching. *Evidence.* Validator report 014. *Implication.* Keep matching active.
]
#blacklist_item(is_new: true)[Dead-end sentinel ruled out this cycle.]
#gate_table(range(65).map(i => (
  [Gate-#i], [$lt.eq 1.0$], [`0.42`], [`1.80`],
  if i == 0 { new-pass-badge } else if calc.rem(i, 5) == 0 { fail-badge } else { pass-badge },
)))
''')
    extracted = compile_pdf(source, tmp_path / "paginated.pdf")
    gate_pages = [page for page in extracted.split("\f") if "Gate-" in page]
    assert len(gate_pages) >= 2
    for page in gate_pages:
        for header in ("Validation gate", "Acceptance bar", "Status"):
            assert header in page
    assert re.findall(r"Gate-(\d+)", extracted) == [str(i) for i in range(65)]
    for text in (
        "Added spectral module",
        "Cycle lesson sentinel",
        "Dead-end sentinel ruled out this cycle.",
    ):
        assert text in extracted


def test_autoresearch_campaign_plots_handles_edge_cases_and_multi_cycle_reset(tmp_path):
    template = ROOT / "skills/autoresearch/template.typ"
    source = tmp_path / "status_report.typ"
    shutil.copy(template, source)
    with source.open("a") as stream:
        stream.write('''
#pagebreak()
// 1. Empty attempts and empty gates
#campaign_plots(prior_attempts: (), new_attempts: (), gates: ())

// 2. Nonpositive scores, zero bar, 3-tuple milestone, max-direction gate, zero ratio, Boolean guard
#campaign_plots(
  prior_attempts: ((1, 0.0), (2, -2.5)),
  new_attempts: ((3, -4.0),),
  bar: 0.0,
  bar_label: [Zero bar],
  milestones: ((1, 0.0, [Zero-pt]),),
  x_exp_range: (-2, -1),
  gates: (
    (label: [Speedup max], value: 3.0, target: 2.0, direction: "max", baseline_value: 0.8, state: "new-pass", value_label: [3.0x]),
    (label: [Exact zero err], ratio: 0.0, baseline_ratio: 5000.0, state: "pass", value_label: [0.0]),
    (label: [Inclusive bar], ratio: 1.0, inclusive: true, state: "pass", value_label: [1.0x]),
    (label: [Bool guard], passed: true, state: "pass"),
  ),
)

// 3. Explicit linear scale, 500-attempt span, and 65-gate overflow selection + cleared highlights
#campaign_plots(
  prior_attempts: ((1, 12.0), (250, 5.0), (490, 2.0)),
  new_attempts: ((500, 1.5),),
  bar: none,
  y_mode: "linear",
  y_label: [Linear loss],
  gates: range(65).map(i => (
    label: [BulkGate-#i],
    ratio: if i == 64 { 1.8 } else { 0.25 },
    state: if i == 64 { "gap" } else { "pass" },
    value_label: if i == 64 [1.8x] else [0.25x],
  )),
)
''')
    extracted = compile_pdf(source, tmp_path / "edges.pdf")
    for expected in (
        "No scored attempts yet",
        "No quantitative gate ratios plotted",
        "Zero-pt",
        "Speedup max",
        "3.0x NEW",
        "Bool guard",
        "Linear loss",
        "BulkGate-64",
        "Showing 16 of 65 gates",
    ):
        assert expected in extracted, expected
    last_page = extracted.split("\f")[-1]
    assert "3.0x NEW" not in last_page


@pytest.mark.parametrize("call, message", [
    (
        "gate_table((([G], [1.0], [0.5], [1.2], pass-badge),), columns: (2fr, 1fr), headers: ([H1], [H2], [H3]))",
        "3 headers but 2 columns",
    ),
    (
        "gate_table((([G1], [1.0], [0.5], [1.2], pass-badge), ([G2], [1.0], [0.5], [1.2])))",
        "row 2 has 4 cells but the table has 5 columns",
    ),
    (
        'campaign_plots(new_attempts: ((1, 2.0),), gates: ((label: [NoState], ratio: 1.5, value_label: [1.5x]),))',
        'must set state to "pass", "new-pass", or "gap"',
    ),
    (
        'campaign_plots(new_attempts: ((1, 2.0),), gates: ((label: [FalsePass], ratio: 1.5, state: "pass", value_label: [1.5x]),))',
        'has passing state "pass" but normalized ratio exceeds the acceptance bar',
    ),
    (
        'campaign_plots(new_attempts: ((1, 2.0),), gates: ((label: [StrictEq], ratio: 1.0, inclusive: false, state: "pass", value_label: [1.0x]),))',
        'has passing state "pass" but normalized ratio exceeds the acceptance bar',
    ),
    (
        'campaign_plots(new_attempts: ((1, 2.0),), x_exp_range: (1, 1))',
        "x_exp_range must be (min_exp, max_exp) with max_exp >= min_exp + 1",
    ),
    (
        'campaign_plots(new_attempts: ((1, 2.0),), milestones: ((1, 2.0, "south", [FourTuple]),))',
        "milestone 1 must be (x, y, label) or (x, y, anchor, dy, label)",
    ),
    (
        'arch_module([Bad], state: "stale")[Body]',
        'arch_module: state must be none, "new", or "updated"',
    ),
    (
        'lesson_item([Bad], confidence: "guess")[Body]',
        'lesson_item: confidence must be "confirmed" or "suspected"',
    ),
])
def test_autoresearch_invalid_inputs_fail_with_named_diagnostic(tmp_path, call, message):
    source = tmp_path / "status_report.typ"
    shutil.copy(ROOT / "skills/autoresearch/template.typ", source)
    with source.open("a") as stream:
        stream.write("\n#" + call + "\n")
    compiled = _run_typst_or_skip_missing_preview_pkg(source, tmp_path / "bad.pdf")
    assert compiled.returncode != 0
    assert message in compiled.stderr


def test_review_paper_template_renders_single_page_and_paginates_audit_table(tmp_path):
    template = ROOT / "skills/review-paper/template.typ"
    assert template.is_file(), "missing skills/review-paper/template.typ"
    source = tmp_path / "review.typ"
    shutil.copy(template, source)

    default_text = compile_pdf(source, tmp_path / "review.pdf")
    pages = [p for p in default_text.split("\f") if p.strip()]
    assert len(pages) == 1, f"expected 1-page review report, got {len(pages)} pages"
    for marker in (
        "Overall quality",
        "Value and framing",
        "Correctness and reproducibility",
        "Evidence strength",
        "Writing and AI signatures",
        "/ 5",
        "VERIFIED",
        "ISSUE",
        "DECISION",
        "Page 1 / 1",
    ):
        assert marker in default_text, f"missing {marker!r} in review-paper template"

    with source.open("a") as stream:
        stream.write('''
#pagebreak()
#audit_table(range(75).map(i => (
  [Check-#i],
  [Location-anchored verification note-#i checking citation and equation consistency.],
  if calc.rem(i, 4) == 0 { state_pill("FIXED") } else if calc.rem(i, 4) == 1 { state_pill("COMMENT") } else if calc.rem(i, 4) == 2 { state_pill("ISSUE") } else { state_pill("VERIFIED") },
)))
''')
    extracted = compile_pdf(source, tmp_path / "paginated.pdf")
    audit_pages = [page for page in extracted.split("\f") if "Check-" in page]
    assert len(audit_pages) >= 2
    for page in audit_pages:
        for header in ("Check area", "Finding or action", "State"):
            assert header in page
    assert re.findall(r"Check-(\d+)", extracted) == [str(i) for i in range(75)]
    assert "FIXED" in extracted and "COMMENT" in extracted


@pytest.mark.parametrize("call, message", [
    (
        "scored_section([Bad high score], 5.5, [Too high])",
        "scored_section: score must lie in [0, 5]",
    ),
    (
        "scored_section([Bad negative score], -0.5, [Too low])",
        "scored_section: score must lie in [0, 5]",
    ),
    (
        'state_pill("BROKEN")',
        'state_pill: kind must be "VERIFIED", "ISSUE", "FIXED", "COMMENT", or "DECISION"',
    ),
    (
        "audit_table((([Area], [Note], state_pill(\"VERIFIED\")),), columns: (1fr, 2fr), headers: ([H1], [H2], [H3]))",
        "3 headers but 2 columns",
    ),
    (
        "audit_table((([A1], [N1], state_pill(\"VERIFIED\")), ([A2], [N2])))",
        "row 2 has 2 cells but the table has 3 columns",
    ),
])
def test_review_paper_invalid_inputs_fail_with_named_diagnostic(tmp_path, call, message):
    source = tmp_path / "review.typ"
    shutil.copy(ROOT / "skills/review-paper/template.typ", source)
    with source.open("a") as stream:
        stream.write("\n#" + call + "\n")
    compiled = _run_typst_or_skip_missing_preview_pkg(source, tmp_path / "bad.pdf")
    assert compiled.returncode != 0
    assert message in compiled.stderr
