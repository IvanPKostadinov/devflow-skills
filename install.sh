#!/usr/bin/env bash
# Links this repo's skills into the user-level skills folders of the coding agents on this machine.
# Safe to run repeatedly. Per-person paths and the profile are set up by the skills on first use.
#
#   ./install.sh                      link for every agent found (~/.cursor, ~/.codex, ~/.claude)
#   ./install.sh cursor claude-code   link only for these agents (cursor, codex, claude-code)
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AGENTS_SKILLS_DIR="$HOME/.agents/skills"   # read by Cursor and Codex
CLAUDE_SKILLS_DIR="$HOME/.claude/skills"   # read by Claude Code (and by Cursor)

want_agents=0
want_claude=0
if [ "$#" -eq 0 ]; then
  { [ -d "$HOME/.cursor" ] || [ -d "$HOME/.codex" ]; } && want_agents=1
  [ -d "$HOME/.claude" ] && want_claude=1
else
  for agent in "$@"; do
    case "$agent" in
      cursor|codex) want_agents=1 ;;
      claude-code) want_claude=1 ;;
      *) echo "unknown agent '$agent'; use cursor, codex or claude-code" >&2; exit 1 ;;
    esac
  done
fi

if [ "$want_agents" = 0 ] && [ "$want_claude" = 0 ]; then
  echo "agents   none found (~/.cursor, ~/.codex, ~/.claude); name one, e.g. ./install.sh cursor"
  exit 1
fi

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

# link_all <skills dir>
link_all() {
  mkdir -p "$1"
  echo "folder   $1"
  local found=0 skill
  for skill in "$REPO_DIR"/skills/*/; do
    [ -f "$skill/SKILL.md" ] || continue
    found=1
    skill="${skill%/}"
    link "$skill" "$1/$(basename "$skill")" "$(basename "$skill")" || true
  done
  [ "$found" = 1 ] || echo "skills   none yet in $REPO_DIR/skills"
}

[ "$want_agents" = 1 ] && link_all "$AGENTS_SKILLS_DIR"
[ "$want_claude" = 1 ] && link_all "$CLAUDE_SKILLS_DIR"
if [ "$want_agents" = 1 ] && [ "$want_claude" = 1 ] && [ -d "$HOME/.cursor" ]; then
  echo "note     Cursor reads both folders, so it lists each skill twice. To avoid that, run ./install.sh cursor codex or ./install.sh claude-code"
fi

CONFIG="$HOME/.config/devflow/config.yml"
if [ -f "$CONFIG" ]; then
  echo "config   $CONFIG"
  profile="$(sed -n 's/^profile:[[:space:]]*//p' "$CONFIG" | head -n 1)"
  profile="${profile/#\~/$HOME}"
  if [ -z "$profile" ]; then
    echo "profile  none; run devflow-workflow to generate one"
  elif [ -f "$profile" ]; then
    echo "profile  $profile"
  else
    echo "profile  $profile is missing; run devflow-workflow to fix it"
  fi
else
  echo "config   not set up yet; run devflow-workflow (or any skill from this repo) to set it up"
fi
