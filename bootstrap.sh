#!/usr/bin/env bash
# bootstrap.sh — copy the testbed materials into a fresh non-git directory.
#
# The point of the testbed is to exercise /agentic-undo-redo-init from a
# directory that is NOT yet a git repo, so the init runs both `git init`
# and `jj git init --colocate` (the full auto-init path).
#
# This repo IS a git repo (so we can ship the materials), but its source/
# files get copied OUT to a fresh location for the actual test.
#
# Usage:
#   ./bootstrap.sh                     # copies into ~/aur-test
#   ./bootstrap.sh /custom/path        # copies into the path you give
#
# After running, cd into the target dir and open Claude Code there.

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$SCRIPT_DIR/source"
DEST="${1:-$HOME/aur-test}"

bold()  { printf '\e[1m%s\e[0m\n' "$1"; }
green() { printf '\e[32m%s\e[0m\n' "$1"; }
red()   { printf '\e[31m%s\e[0m\n' "$1" >&2; }

if [[ ! -d "$SRC" ]]; then
  red "✗ source/ not found at $SRC"
  exit 1
fi

if [[ -e "$DEST" ]]; then
  red "✗ $DEST already exists. Pick a different path or rm -rf it first."
  exit 1
fi

bold "Copying testbed materials"
echo "  source -- $SRC"
echo "  dest   -- $DEST"
echo

mkdir -p "$DEST"
cp "$SRC"/* "$DEST/"
green "  ✓ copied"
echo

# Sanity check: confirm $DEST is NOT inside a git repo.
if (cd "$DEST" && git rev-parse --git-dir >/dev/null 2>&1); then
  red "  ⚠  $DEST appears to be inside an existing git tree."
  red "     This is fine — /agentic-undo-redo-init will run jj colocate"
  red "     against that existing git repo instead of creating a new one."
  red "     If you want the full auto-git-init path, pick a destination"
  red "     outside any existing git tree (e.g. /tmp/aur-test)."
else
  green "  ✓ $DEST is not inside a git repo — perfect for testing the auto-git-init path."
fi
echo

bold "Next"
cat <<EOF
  1. cd $DEST
  2. Open Claude Code there. Either via the CLI:
       claude
     or open Claude Code's app and navigate to that directory.
  3. Inside Claude Code, type:
       /agentic-undo-redo-init
     This auto-runs git init (since the dir isn't a git repo yet),
     then jj git init --colocate.
  4. Ask Claude something concrete, e.g.:
       Rewrite story.md so it's set in a desert instead of a coast.
  5. Type /undo. Watch the file revert.
  6. Type /redo. Watch it come back.
  7. Optional: !diff -u <(git show HEAD:story.md 2>/dev/null) story.md
     (or just open story.md and eyeball)
  8. Cleanup when done:
       cd ~ && rm -rf "$DEST"

EOF
