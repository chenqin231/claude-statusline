#!/usr/bin/env bash
# claude-statusline installer
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CLAUDE_DIR="$HOME/.claude"
DEST="$CLAUDE_DIR/statusline-command.sh"
SETTINGS="$CLAUDE_DIR/settings.json"

echo "Installing claude-statusline..."

# Copy script
cp "$SCRIPT_DIR/statusline.sh" "$DEST"
chmod +x "$DEST"
echo "  Installed: $DEST"

# Update settings.json
if [ -f "$SETTINGS" ]; then
  if command -v jq >/dev/null 2>&1; then
    tmp=$(mktemp)
    jq '.statusLine = {"type": "command", "command": "bash ~/.claude/statusline-command.sh", "padding": 0}' "$SETTINGS" > "$tmp"
    mv "$tmp" "$SETTINGS"
    echo "  Updated:   $SETTINGS"
  else
    echo "  Warning: jq not found, please manually add to $SETTINGS:"
    echo '    "statusLine": {"type": "command", "command": "bash ~/.claude/statusline-command.sh", "padding": 0}'
  fi
else
  mkdir -p "$CLAUDE_DIR"
  cat > "$SETTINGS" <<'JSON'
{
  "statusLine": {
    "type": "command",
    "command": "bash ~/.claude/statusline-command.sh",
    "padding": 0
  }
}
JSON
  echo "  Created:   $SETTINGS"
fi

echo ""
echo "Done! Restart Claude Code to see the rainbow status line."
