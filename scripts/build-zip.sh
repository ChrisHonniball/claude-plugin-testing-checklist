#!/usr/bin/env bash
#
# build-zip.sh — builds the uploadable packages for the testing-checklist plugin
#
# Why this exists:
#   The repo is the source of truth, but claude.ai and the desktop app install
#   from uploaded archives. This script turns the source folders into the two
#   files people actually upload, so they never have to zip anything by hand:
#
#   dist/testing-checklist.plugin
#       The whole plugin. Upload it in Customize > Plugins > Add > Upload plugin,
#       or an Owner uploads it in Organization settings > Plugins & skills.
#       The archive must hold exactly one .claude-plugin/plugin.json, so it's
#       built from *inside* the plugin folder:
#           .claude-plugin/plugin.json
#           skills/test-checklist/SKILL.md
#           README.md
#
#   dist/test-checklist.zip
#       Just the skill, for anyone who'd rather add it under Customize > Skills
#       than install the plugin. The uploader expects the skill's own folder at
#       the top of the archive:
#           test-checklist/SKILL.md
#
#   Run this after every edit to the plugin, then commit the source changes and
#   the rebuilt dist/ files together so the downloads always match the source.
#
# Usage (from anywhere):
#   ./scripts/build-zip.sh

# Stop on the first error, on use of an unset variable, and on a failure
# anywhere in a pipeline, so a half-built package never gets left behind.
set -euo pipefail

# Resolve paths from this script's own location, so it works no matter which
# directory it's called from.
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PLUGIN_NAME="testing-checklist"
SKILL_NAME="test-checklist"
PLUGIN_DIR="$REPO_ROOT/plugins/$PLUGIN_NAME"
SKILLS_DIR="$PLUGIN_DIR/skills"
OUT_DIR="$REPO_ROOT/dist"
OUT_PLUGIN="$OUT_DIR/$PLUGIN_NAME.plugin"
OUT_SKILL="$OUT_DIR/$SKILL_NAME.zip"

# Fail early with a clear message if a required file is missing, rather than
# producing a broken archive that would only fail later, at upload time.
for required in "$PLUGIN_DIR/.claude-plugin/plugin.json" "$SKILLS_DIR/$SKILL_NAME/SKILL.md"; do
  if [[ ! -f "$required" ]]; then
    echo "error: missing $required" >&2
    exit 1
  fi
done

# The skill loader reads the name and description from the YAML frontmatter at
# the top of SKILL.md. A file that doesn't start with '---' won't be recognized
# as a skill, so check for it before packaging.
if [[ "$(head -n 1 "$SKILLS_DIR/$SKILL_NAME/SKILL.md")" != "---" ]]; then
  echo "error: SKILL.md must start with a '---' frontmatter block" >&2
  exit 1
fi

# If the Claude Code CLI is installed, run its validator too. It checks the
# manifest fields and skill layout the same way an install would. It's
# optional, so the script still works on machines without Claude Code.
if command -v claude >/dev/null 2>&1; then
  claude plugin validate "$PLUGIN_DIR" >/dev/null
  echo "Plugin passed 'claude plugin validate'"
fi

mkdir -p "$OUT_DIR"

# Remove previous builds first. 'zip' adds to an existing archive instead of
# replacing it, which would leave deleted files lingering in the package.
rm -f "$OUT_PLUGIN" "$OUT_SKILL"

# zip flags used below:
#   -r  include folders' contents
#   -X  leave out extra file attributes (owner IDs and the like), so builds
#       don't differ just because they ran on different machines
#   -x  skip macOS and editor junk files that shouldn't ship

# Plugin archive: zip the plugin folder's *contents*, so .claude-plugin/ sits
# at the top level of the archive.
(
  cd "$PLUGIN_DIR"
  zip -r -X "$OUT_PLUGIN" . -x "*.DS_Store" "*~" "*.swp" >/dev/null
)

# Skill-only archive: zip from the skills folder, so the archive's top level
# is the 'test-checklist/' folder itself.
(
  cd "$SKILLS_DIR"
  zip -r -X "$OUT_SKILL" "$SKILL_NAME" -x "*.DS_Store" "*~" "*.swp" >/dev/null
)

# List what went into each archive so the layout can be checked at a glance.
echo "Built $OUT_PLUGIN"
unzip -l "$OUT_PLUGIN"
echo "Built $OUT_SKILL"
unzip -l "$OUT_SKILL"
