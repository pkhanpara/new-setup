#!/bin/bash
# Install the Claude Code status line: symlink the script into ~/.claude and
# point the statusLine setting in ~/.claude/settings.json at it. Needs jq and git.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)

command -v jq >/dev/null || { echo "jq is required (sudo apt-get install -y jq)"; exit 1; }

mkdir -p ~/.claude
ln -bsf "$here/statusline-command.sh" ~/.claude/statusline-command.sh
echo "Linked ~/.claude/statusline-command.sh -> $here/statusline-command.sh"

settings=~/.claude/settings.json
[ -f "$settings" ] || echo '{}' > "$settings"
tmp=$(mktemp)
jq '.statusLine = {"type": "command", "command": "bash ~/.claude/statusline-command.sh"}' "$settings" > "$tmp"
cp "$settings" "$settings.bak"
mv "$tmp" "$settings"
echo "Set statusLine in $settings (old copy at $settings.bak)"
