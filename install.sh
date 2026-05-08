#!/usr/bin/env bash
#
# install.sh — Claude Code sound hooks installer
#
# Copies the helper script and bundled sound files into ~/.claude/.
# Does NOT modify settings.json — you append the hook entries
# yourself (see settings-snippet.json) or ask Claude to merge them.
#
# Existing files in ~/.claude/sounds/ are kept; the installer only
# fills in missing ones, so your customisations are safe.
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

for sound in help.wav done.wav; do
  src="$SCRIPT_DIR/sounds/$sound"
  dst="$DEST_SOUNDS/$sound"
  if [[ ! -f "$src" ]]; then
    echo "  skipped $sound — not bundled in this checkout"
    continue
  fi
  if [[ -e "$dst" ]]; then
    echo "  kept existing $dst"
  else
    cp "$src" "$dst"
    echo "✓ installed $dst"
  fi
done

cat <<EOF

Next steps:
  1. Append the entries from settings-snippet.json to your
     ~/.claude/settings.json under hooks.Notification and hooks.Stop.
     (See README for the exact JSON.) Do NOT replace existing hooks.

  2. Open the /hooks menu in Claude Code once to reload config,
     or restart your session. New sessions pick the hooks up
     automatically.

To use your own sounds, drop them at:
  $DEST_SOUNDS/help.wav   (plays when Claude needs your attention)
  $DEST_SOUNDS/done.wav   (plays when Claude finishes a turn)
EOF
