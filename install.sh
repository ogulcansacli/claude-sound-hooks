#!/usr/bin/env bash
#
# install.sh — Claude Code sound hooks installer
#
# Copies the helper script to ~/.claude/scripts/ and creates the
# ~/.claude/sounds/ directory. Does NOT modify settings.json — you
# add the hook entries yourself (see settings-snippet.json) or ask
# Claude to merge them in a session.
#
# Usage:
#   ./install.sh
#

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST_SCRIPTS="$HOME/.claude/scripts"
DEST_SOUNDS="$HOME/.claude/sounds"

if [[ "$(uname)" != "Darwin" ]]; then
  echo "warning: this hook uses 'afplay' and AppleScript — macOS only." >&2
fi

mkdir -p "$DEST_SCRIPTS" "$DEST_SOUNDS"

cp "$SCRIPT_DIR/play-sound-if-bg.sh" "$DEST_SCRIPTS/play-sound-if-bg.sh"
chmod +x "$DEST_SCRIPTS/play-sound-if-bg.sh"

echo "✓ installed $DEST_SCRIPTS/play-sound-if-bg.sh"
echo "✓ created   $DEST_SOUNDS/"
echo
echo "Next steps:"
echo "  1. Drop your sound files at:"
echo "       $DEST_SOUNDS/help.wav   (plays when Claude needs your attention)"
echo "       $DEST_SOUNDS/done.wav   (plays when Claude finishes a turn)"
echo
echo "     Or use macOS built-ins:"
echo "       cp /System/Library/Sounds/Funk.aiff  $DEST_SOUNDS/help.wav"
echo "       cp /System/Library/Sounds/Glass.aiff $DEST_SOUNDS/done.wav"
echo
echo "  2. Merge settings-snippet.json into ~/.claude/settings.json"
echo "     (see README for the exact JSON to append)."
echo
echo "  3. Open the /hooks menu in Claude Code once to reload config,"
echo "     or restart the session."
