#!/usr/bin/env bash
#
# play-sound-if-bg.sh
# ---------------------------------------------------------------
# Play an audio file via afplay, but only when the terminal is
# NOT the frontmost application. Kills any currently playing
# afplay first so back-to-back hooks don't overlap.
#
# Designed as a Claude Code hook helper for the Notification and
# Stop events — keeps you informed when the terminal is in the
# background, silent when you're already watching.
#
# Usage:
#   play-sound-if-bg.sh <path-to-sound-file>
#
# Environment:
#   CLAUDE_SOUND_FORCE=1   bypass the frontmost-app check (debug)
#
# Exit codes:
#   0  played, or intentionally skipped (terminal frontmost)
#   1  invalid arguments
#

set -u

SOUND="${1:-}"

if [[ -z "$SOUND" ]]; then
  echo "usage: $(basename "$0") <sound-file>" >&2
  exit 1
fi

# Missing file should not break a hook chain — exit silently.
[[ ! -f "$SOUND" ]] && exit 0

# Terminal apps to silence: playing a sound while you're already
# staring at the terminal is just noise. Add yours if missing.
TERMINAL_APPS=(
  Terminal
  iTerm
  iTerm2
  Ghostty
  WezTerm
  Alacritty
  kitty
  Warp
  Hyper
  Tabby
)

if [[ "${CLAUDE_SOUND_FORCE:-0}" != "1" ]]; then
  FRONT=$(osascript -e \
    'tell application "System Events" to get name of first process whose frontmost is true' \
    2>/dev/null)

  for app in "${TERMINAL_APPS[@]}"; do
    [[ "$FRONT" == "$app" ]] && exit 0
  done
fi

# Stop anything currently playing so rapid events don't pile up.
killall afplay 2>/dev/null

exec afplay "$SOUND"
