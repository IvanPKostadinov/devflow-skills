#!/usr/bin/env bash
# Links this repo's skills into Cursor's user folder. Safe to run repeatedly.
# Per-person paths and the profile are set up by the skills on first use.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CURSOR_DIR="$HOME/.cursor"
CURSOR_SKILLS_DIR="$CURSOR_DIR/skills"

# link <source> <target> <label>
link() {
  if [ -L "$2" ] && [ "$(readlink "$2")" = "$1" ]; then
    echo "ok       $3"
  elif [ -e "$2" ] || [ -L "$2" ]; then
    echo "skipped  $3 ($2 exists and is not a link to this repo)"
    return 1
  else
    ln -s "$1" "$2"
    echo "linked   $3 -> $2"
  fi
}

mkdir -p "$CURSOR_SKILLS_DIR"
found=0
for skill in "$REPO_DIR"/skills/*/; do
  [ -f "$skill/SKILL.md" ] || continue
  found=1
  skill="${skill%/}"
  link "$skill" "$CURSOR_SKILLS_DIR/$(basename "$skill")" "$(basename "$skill")" || true
done
[ "$found" = 1 ] || echo "skills   none yet in $REPO_DIR/skills"

CONFIG="$HOME/.config/devflow/config.yml"
if [ -f "$CONFIG" ]; then
  echo "config   $CONFIG"
else
  echo "config   not set up yet; run /devflow-workflow (or any skill from this repo) to set it up"
fi
