#!/usr/bin/env bash
# Installs StoryScope (MIT, github.com/jenna-russell/storyscope) into ~/tools/storyscope
# with its own virtualenv, and installs the Claude skill at user scope.
set -euo pipefail
DEST="${STORYSCOPE_HOME:-$HOME/tools/storyscope}"
SKILL_SRC="$(cd "$(dirname "$0")" && pwd)"
SKILL_DST="$HOME/.claude/skills/storyscope"

command -v git >/dev/null || { echo "git is required"; exit 1; }
command -v python3 >/dev/null || { echo "python3 is required"; exit 1; }

if [ -d "$DEST/.git" ]; then
  echo "Updating $DEST"; git -C "$DEST" pull --ff-only
else
  mkdir -p "$(dirname "$DEST")"
  git clone https://github.com/jenna-russell/storyscope.git "$DEST"
fi
[ -d "$DEST/.venv" ] || python3 -m venv "$DEST/.venv"
"$DEST/.venv/bin/pip" install --upgrade pip >/dev/null
"$DEST/.venv/bin/pip" install -r "$DEST/requirements.txt"

mkdir -p "$SKILL_DST"
cp "$SKILL_SRC/SKILL.md" "$SKILL_DST/SKILL.md"
cp "$SKILL_SRC/install-storyscope.sh" "$SKILL_DST/install-storyscope.sh"

"$DEST/.venv/bin/python" -c "import xgboost, shap, pandas; print('imports OK')"
echo "Installed: $DEST"
echo "Skill:     $SKILL_DST  (start a new Claude Code session to load it)"
echo "Set OPENAI_API_KEY / ANTHROPIC_API_KEY / GOOGLE_CLOUD_PROJECT before running paid stages."
