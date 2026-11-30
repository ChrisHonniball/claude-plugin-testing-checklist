#!/usr/bin/env bash
#
# build-zip.sh — packages the test-checklist skill into an uploadable .zip
#
# Why this exists:
#   claude.ai and the Claude desktop app install custom skills from a .zip
#   upload (Customize > Skills > + > Upload skill). The zip must contain the
#   skill's folder with SKILL.md inside it, e.g.:
#
#       test-checklist.zip
#       └── test-checklist/
#           └── SKILL.md
#
#   Run this after every edit to test-checklist/SKILL.md so dist/ always holds
#   a zip that matches the source, then commit both together.
#
# Usage (from anywhere):
#   ./scripts/build-zip.sh

# Stop on the first error, on use of an unset variable, and on a failure
# anywhere in a pipeline, so a half-built zip never gets left behind silently.
set -euo pipefail

# Resolve the repo root from this script's own location, so the script works
# no matter which directory it's called from.
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SKILL_DIR="test-checklist"
OUT_DIR="$REPO_ROOT/dist"
OUT_ZIP="$OUT_DIR/$SKILL_DIR.zip"

# Fail early with a clear message if the skill file is missing, rather than
# producing an empty or broken zip that would only fail later at upload time.
if [[ ! -f "$REPO_ROOT/$SKILL_DIR/SKILL.md" ]]; then
  echo "error: $SKILL_DIR/SKILL.md not found in $REPO_ROOT" >&2
  exit 1
fi

# The skill loader reads the name and description from the YAML frontmatter at
# the top of SKILL.md. A file that doesn't start with '---' won't be recognized
# as a skill, so check for it before packaging.
if [[ "$(head -n 1 "$REPO_ROOT/$SKILL_DIR/SKILL.md")" != "---" ]]; then
  echo "error: SKILL.md must start with a '---' frontmatter block" >&2
  exit 1
fi

mkdir -p "$OUT_DIR"

# Remove any previous build first. 'zip' adds to an existing archive instead of
# replacing it, which would leave deleted files lingering in the package.
rm -f "$OUT_ZIP"

# Zip from the repo root so the archive keeps the 'test-checklist/' folder at
# its top level, which is the layout the uploader expects.
#   -r  include the folder's contents
#   -X  leave out extra file attributes (owner IDs, timestamps), which keeps
#       the zip the same from one build to the next when nothing changed
#   -x  skip macOS and editor junk files that shouldn't ship
(
  cd "$REPO_ROOT"
  zip -r -X "$OUT_ZIP" "$SKILL_DIR" -x "*.DS_Store" "*~" "*.swp" >/dev/null
)

echo "Built $OUT_ZIP"
# List the archive's contents so the layout can be checked at a glance.
unzip -l "$OUT_ZIP"
