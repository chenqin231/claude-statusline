#!/usr/bin/env bash
# claude-statusline uninstaller
set -e

CLAUDE_DIR="$HOME/.claude"
DEST="$CLAUDE_DIR/statusline-command.sh"
SETTINGS="$CLAUDE_DIR/settings.json"

echo "Uninstalling claude-statusline..."

# Remove script
if [ -f "$DEST" ]; then
  rm "$DEST"
  echo "  Removed: $DEST"
fi

# Reset statusLine in settings.json
if [ -f "$SETTINGS" ] && command -v jq >/dev/null 2>&1; then
  tmp=$(mktemp)
  jq 'del(.statusLine)' "$SETTINGS" > "$tmp"
  mv "$tmp" "$SETTINGS"
  echo "  Reset:   statusLine removed from $SETTINGS"
fi

echo ""
echo "Done! Restart Claude Code to apply."
