# Claude Code Sound Hooks

Play a sound when Claude Code needs your attention, and a different sound when it finishes responding — but only when your terminal is in the background. Stop tabbing back to check whether Claude is still thinking.

**macOS only.** Uses `afplay` and AppleScript to detect the frontmost app.

---

## What it does

| Event | Sound | Trigger |
|---|---|---|
| `Notification` | `help.wav` | Claude is asking a question or waiting on a permission prompt |
| `Stop` | `done.wav` | Claude finished its turn |

The helper script:

- **Skips silently** if your terminal is the frontmost app — no point making noise when you're already watching.
- **Kills any currently playing sound** before starting a new one, so back-to-back events don't overlap.
- **Runs async**, so Claude never waits on audio.

Detected terminal apps (frontmost = silent): Terminal, iTerm / iTerm2, Ghostty, WezTerm, Alacritty, kitty, Warp, Hyper, Tabby. Edit the `TERMINAL_APPS` array in `play-sound-if-bg.sh` if yours is missing.

---

## Install

### Option A — Ask Claude to install it

Open Claude Code in any project and paste:

> Install the sound hooks from `https://github.com/ogulcansacli/claude-sound-hooks`. Clone or download the repo, run `install.sh`, and merge the entries from `settings-snippet.json` into my `~/.claude/settings.json` without overwriting my existing hooks. Then remind me to open `/hooks` once to reload the config.

Claude will handle the clone, copy the script and the bundled sounds, and merge the JSON. Works out of the box — no extra files needed.

### Option B — Manual install

```bash
git clone https://github.com/ogulcansacli/claude-sound-hooks.git
cd claude-sound-hooks
./install.sh
```

This installs the helper script to `~/.claude/scripts/play-sound-if-bg.sh` and copies the bundled `help.wav` and `done.wav` into `~/.claude/sounds/` (existing files are kept — your customisations are safe).

Then open `~/.claude/settings.json` and **append** these two entries to the `Notification` and `Stop` arrays under `hooks` (do NOT replace anything that's already there):

```json
{
  "hooks": {
    "Notification": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "bash $HOME/.claude/scripts/play-sound-if-bg.sh $HOME/.claude/sounds/help.wav",
            "async": true
          }
        ]
      }
    ],
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "bash $HOME/.claude/scripts/play-sound-if-bg.sh $HOME/.claude/sounds/done.wav",
            "async": true
          }
        ]
      }
    ]
  }
}
```

If `Notification` or `Stop` doesn't exist yet in your `settings.json`, just add the whole key.

After saving, open the `/hooks` menu in Claude Code once (this reloads the config) or restart your session. New sessions pick the hooks up automatically.

---

## Sounds

The repo ships with two ready-to-go sounds in `sounds/`:

| File | Plays on | Mood |
|---|---|---|
| `help.wav` | `Notification` — Claude wants your attention | "hey, look here" |
| `done.wav` | `Stop` — Claude finished its turn | "all done" |

`install.sh` copies them to `~/.claude/sounds/`. To use your own, just drop replacement files at the same paths:

```
~/.claude/sounds/help.wav
~/.claude/sounds/done.wav
```

Any format `afplay` accepts works (`.wav`, `.aiff`, `.mp3`, `.m4a`).

### Or use macOS built-in sounds

```bash
cp /System/Library/Sounds/Funk.aiff  ~/.claude/sounds/help.wav
cp /System/Library/Sounds/Glass.aiff ~/.claude/sounds/done.wav
```

Other built-ins worth trying: `Glass`, `Hero`, `Ping`, `Pop`, `Submarine`, `Tink`, `Funk`, `Blow`, `Bottle`, `Frog`, `Morse`, `Purr`, `Sosumi`. List them with `ls /System/Library/Sounds/`.

---

## Test it

Force the script to play even when terminal is frontmost:

```bash
CLAUDE_SOUND_FORCE=1 ~/.claude/scripts/play-sound-if-bg.sh ~/.claude/sounds/done.wav
```

Without `CLAUDE_SOUND_FORCE`, you'll need to focus another app (or another Space) within ~1s of triggering Claude to actually hear it.

---

## Disable / Uninstall

**Temporarily disable:** open `/hooks` in Claude Code and toggle the entries off.

**Remove permanently:**

```bash
rm ~/.claude/scripts/play-sound-if-bg.sh
rm -rf ~/.claude/sounds
```

Then delete the two entries you added under `hooks.Notification` and `hooks.Stop` in `~/.claude/settings.json`.

---

## How the hook events work

- **Notification** fires when Claude Code surfaces something that needs your attention — a permission prompt, an interactive question, a long-running tool that wants confirmation.
- **Stop** fires when Claude finishes producing output for the current turn (including after `/clear`, `/resume`, or compaction).

If both fire close together (rare but possible), the `killall afplay` step ensures only the latest sound plays through.

Full reference: [Claude Code hooks docs](https://docs.claude.com/en/docs/claude-code/hooks).

---

## License

MIT — see [LICENSE](LICENSE).
