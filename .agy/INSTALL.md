# Installing sci-brain for Google Antigravity (`agy`)

Enable all 16 sci-brain skills in the Antigravity CLI (`agy`), Antigravity IDE,
and Antigravity 2.0 through either native plugin installation
(`.antigravity-plugin/plugin.json`) or live-updating skill symlinks.

## Prerequisites

- Git
- Optional for PDF rendering and compilation: `python3 -m pip install --user pymupdf4llm` and `typst` (>= 0.14)

## Option A: Native plugin install (`agy plugin`)

1. **Clone and install the plugin:**
   ```bash
   git clone https://github.com/QuantumBFS/sci-brain.git ~/.gemini/sci-brain
   agy plugin install ~/.gemini/sci-brain
   ```

2. **Verify:**
   ```bash
   agy plugin list
   agy plugin validate ~/.gemini/sci-brain
   ```

3. **Update later:**
   ```bash
   git -C ~/.gemini/sci-brain pull
   agy plugin install ~/.gemini/sci-brain
   ```

4. **Uninstall:**
   ```bash
   agy plugin uninstall sci-brain
   rm -rf ~/.gemini/sci-brain
   ```

## Option B: Live-updating skill symlinks

Antigravity discovers global skills from `~/.gemini/config/skills/` and
`~/.agents/skills/` (shared with Codex and pi), and workspace skills from
`.agents/skills/` or `.agents/skills.json`. Symlinking updates every skill
immediately on `git pull`:

1. **Clone the repository:**
   ```bash
   git clone https://github.com/QuantumBFS/sci-brain.git ~/.gemini/sci-brain
   ```

2. **Symlink each skill directory into `~/.gemini/config/skills` (or `~/.agents/skills` to share across `agy`, Codex, and pi):**
   ```bash
   TARGET_SKILLS="$HOME/.gemini/config/skills"
   mkdir -p "$TARGET_SKILLS"
   SCI_BRAIN_DIR="$HOME/.gemini/sci-brain"
   for skill_dir in "$SCI_BRAIN_DIR"/skills/*; do
     [ -f "$skill_dir/SKILL.md" ] || continue
     skill_link="$TARGET_SKILLS/$(basename "$skill_dir")"
     if [ -e "$skill_link" ] || [ -L "$skill_link" ]; then
       echo "skip existing: $skill_link"
     else
       ln -s "$skill_dir" "$skill_link"
     fi
   done
   ```

   Existing paths are skipped so the installer never overwrites another local
   skill. Review any reported name collisions manually.

3. **Verify:**
   ```bash
   find -L ~/.gemini/config/skills -mindepth 2 -maxdepth 2 -name SKILL.md -print | sort
   ```

   You should see the sci-brain skill entry points, including
   `brainstorm-ideas/SKILL.md`, `autoresearch/SKILL.md`, and
   `know-me-better/SKILL.md`.

4. **Team / workspace sharing (optional):** register a checkout in your project's
   `.agents/skills.json` without symlinks:
   ```json
   {
     "entries": [
       { "path": "~/.gemini/sci-brain/skills" }
     ]
   }
   ```

5. **Uninstall symlinks:**
   ```bash
   TARGET_SKILLS="$HOME/.gemini/config/skills"
   SCI_BRAIN_DIR="$HOME/.gemini/sci-brain"
   for skill_dir in "$SCI_BRAIN_DIR"/skills/*; do
     [ -f "$skill_dir/SKILL.md" ] || continue
     skill_link="$TARGET_SKILLS/$(basename "$skill_dir")"
     [ -L "$skill_link" ] && [ "$(readlink "$skill_link")" = "$skill_dir" ] && rm "$skill_link"
   done
   ```

See the [Antigravity skills and plugins documentation](https://antigravity.google/docs/skills) for full discovery precedence.

## Resource paths and per-skill installs

Run skills from your project directory. Agents locate helper scripts and templates
from each loaded SKILL.md's real directory, following symlinks. Shared writing
resources ship inside `how-to-write-ideas-report/references/`; include that skill
when installing survey or writing workflows selectively via `include_only`.
Cross-skill dependencies are located by public skill name in the agent's catalog.
Advisor profiles under `advisors/` use the full checkout.
