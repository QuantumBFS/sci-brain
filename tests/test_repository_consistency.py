"""Cross-file invariants for skill discovery and public documentation."""

import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SKILLS = ROOT / "skills"


def _skills() -> dict[str, Path]:
    discovered = {}
    for skill_file in sorted(SKILLS.glob("*/SKILL.md")):
        text = skill_file.read_text()
        match = re.search(r"^name:\s*([a-z0-9-]+)\s*$", text, re.MULTILINE)
        assert match, f"missing valid frontmatter name: {skill_file}"
        name = match.group(1)
        assert name not in discovered, f"duplicate public skill name: {name}"
        discovered[name] = skill_file
    return discovered


def test_skill_directory_matches_public_name():
    for name, skill_file in _skills().items():
        assert skill_file.parent.name == name


def test_public_docs_cover_every_skill_and_current_count():
    skills = _skills()
    readme = (ROOT / "README.md").read_text()
    guide = (ROOT / "CLAUDE.md").read_text()

    assert f"The {len(skills)} skills" in guide
    for name in skills:
        assert f"/{name}" in readme, f"README missing /{name}"
        assert f"**{name}**" in guide, f"CLAUDE.md missing {name}"


def _description(skill_file: Path) -> str:
    match = re.search(r"^description:\s*(.+?)\s*$", skill_file.read_text(), re.MULTILINE)
    assert match, f"missing description: {skill_file}"
    return match.group(1)


def test_trigger_prefix_matches_skill_kind():
    for name, skill_file in _skills().items():
        desc = _description(skill_file)
        prefix = "Agentic trigger. Use when " if name.startswith("how-to-") else "User trigger. Use when "
        assert desc.startswith(prefix), f"{name}: {desc!r}"
        assert desc.count(". ") == 1, f"{name}: description must be one sentence after the prefix"


def test_readme_tables_mirror_frontmatter_descriptions():
    readme = (ROOT / "README.md").read_text()
    for name, skill_file in _skills().items():
        desc = _description(skill_file).split("Use when ", 1)[1]
        row = f"| [`{name}`](skills/{name}/) | {desc} |"
        assert row in readme, f"README row out of sync for {name}:\n{row}"


def test_readme_migration_table_covers_renamed_skills():
    readme = (ROOT / "README.md").read_text()
    renamed = {
        "/download-ref": "/how-to-download-ref",
        "/conversation-dump": "/dump-chat-history",
        "/figure-taste": "/how-to-review-figure",
        "/flow": "/how-to-flow",
        "/paper-writer": "/write-paper",
        "/paper-reviewer": "/review-paper",
        "/slide-writer": "/write-slides",
        "/incarnate": "/create-advisor",
    }
    for old, new in renamed.items():
        assert re.search(rf"\| `{re.escape(old)}` \| `{re.escape(new)}`", readme), old


def test_agent_entrypoint_routes_to_canonical_guide():
    agents = (ROOT / "AGENTS.md").read_text()
    assert "[CLAUDE.md](CLAUDE.md)" in agents
    assert "pytest -q" in agents


def test_install_guides_discover_individual_skill_folders():
    for path in (ROOT / ".agy" / "INSTALL.md",
                 ROOT / ".codex" / "INSTALL.md",
                 ROOT / ".opencode" / "INSTALL.md",
                 ROOT / ".pi" / "INSTALL.md"):
        text = path.read_text()
        assert 'skill_dir in "$SCI_BRAIN_DIR"/skills/*' in text
        assert '[ -f "$skill_dir/SKILL.md" ]' in text
        assert "skills/sci-brain" not in text
    agy_install = (ROOT / ".agy" / "INSTALL.md").read_text()
    assert "agy plugin install" in agy_install
    assert "find -L ~/.gemini/config/skills" in agy_install
    # The Codex verify step lists SKILL.md through symlinked skill folders, so
    # `find` must follow links or it prints nothing after a successful install.
    codex = (ROOT / ".codex" / "INSTALL.md").read_text()
    assert "find -L ~/.agents/skills" in codex
    # pi and Codex share the global ~/.agents/skills discovery path.
    pi = (ROOT / ".pi" / "INSTALL.md").read_text()
    assert "find -L ~/.agents/skills" in pi
    assert "pi install npm:sci-brain" in pi


def test_retired_public_skill_names_do_not_reappear():
    current_files = [
        ROOT / ".gitignore",
        ROOT / "README.md",
        ROOT / "CLAUDE.md",
        *SKILLS.glob("*/SKILL.md"),
    ]
    for path in current_files:
        assert "researchstyle" not in path.read_text(), path


def test_folded_stage_names_do_not_reappear_in_public_docs_or_skills():
    retired = ("survey-writer", "idea-writer", "import-dialog", "soul-extraction")
    current_files = [
        ROOT / "CLAUDE.md",
        *SKILLS.glob("*/SKILL.md"),
        *SKILLS.glob("how-to-write-ideas-report/references/*.md"),
    ]
    offenders = {
        str(path.relative_to(ROOT)): [name for name in retired if name in path.read_text()]
        for path in current_files
        if any(name in path.read_text() for name in retired)
    }
    assert offenders == {}

    readme = (ROOT / "README.md").read_text()
    expected_migrations = {
        "/survey-writer": "/survey",
        "/idea-writer": "/how-to-write-ideas-report",
        "/import-dialog": "/create-advisor",
        "/soul-extraction": "/create-advisor",
    }
    for old, new in expected_migrations.items():
        assert re.search(rf"\| `{re.escape(old)}` \| `{re.escape(new)}`", readme)


def test_report_templates_name_the_canonical_bibliography():
    for skill in ("survey", "how-to-write-ideas-report"):
        for filename in ("template.typ", "template.bib"):
            text = (SKILLS / skill / filename).read_text()
            assert ".knowledge/references.bib" in text, (skill, filename)
            assert "project's ref.bib" not in text, (skill, filename)


def test_release_manifests_share_one_version_and_tag_gate_checks_it():
    package = json.loads((ROOT / "package.json").read_text())
    plugin = json.loads((ROOT / ".claude-plugin" / "plugin.json").read_text())
    agy_plugin = json.loads((ROOT / ".antigravity-plugin" / "plugin.json").read_text())
    marketplace = json.loads(
        (ROOT / ".claude-plugin" / "marketplace.json").read_text()
    )
    marketplace_version = next(
        item["version"] for item in marketplace["plugins"]
        if item["name"] == "sci-brain"
    )
    assert package["version"] == plugin["version"] == agy_plugin["version"] == marketplace_version
    assert agy_plugin["logo"] == "assets/icon.svg"

    publish = (ROOT / ".github" / "workflows" / "publish.yml").read_text()
    assert "GITHUB_REF_NAME" in publish
    assert "require('./package.json').version" in publish


def test_ci_whitespace_check_compares_committed_range():
    workflow = (ROOT / ".github" / "workflows" / "ci.yml").read_text()
    assert "fetch-depth: 0" in workflow
    assert 'git diff --check "${{ github.event.pull_request.base.sha }}...HEAD"' in workflow


def test_logo_svg_is_valid_linked_in_readme_and_packaged():
    import xml.etree.ElementTree as ET

    for svg_name in ("logo.svg", "icon.svg"):
        logo = ROOT / "assets" / svg_name
        assert logo.is_file(), f"missing assets/{svg_name}"
        raw_svg = logo.read_text()
        assert "stroke:" not in raw_svg.lower(), "logo must not use CSS strokes"
        root = ET.fromstring(raw_svg)
        assert root.tag.endswith("svg")
        assert root.attrib.get("viewBox"), f"{svg_name} must define a viewBox"
        paths = 0
        for elem in root.iter():
            assert not elem.tag.endswith(("script", "image", "line", "circle", "ellipse", "polyline", "polygon", "use")), (
                f"disallowed line/dot/external tag {elem.tag}"
            )
            for attr in elem.attrib:
                assert not attr.lower().startswith("on"), f"disallowed event attribute {attr}"
                assert not attr.lower().endswith("href"), f"disallowed external reference {attr}"
            assert elem.attrib.get("stroke", "none") == "none", "logo must use pure bulk fills without strokes"
            if elem.tag.endswith("path"):
                assert elem.attrib.get("fill") not in (None, "none")
                d_attr = elem.attrib.get("d", "").strip()
                assert d_attr.endswith(("Z", "z")), "every bulk logo path must be closed"
                paths += 1
        assert paths >= 4

    readme = (ROOT / "README.md").read_text()
    assert "assets/logo.svg" in readme
    package = json.loads((ROOT / "package.json").read_text())
    assert "assets" in package["files"]
