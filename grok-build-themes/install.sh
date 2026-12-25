#!/usr/bin/env bash
# Install Grok Build themes + completion sound into local Cursor / Grok Build.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
VSIX="$ROOT/grok-build-themes-local-1.0.0.vsix"
SOUND_SRC="$ROOT/sounds/agent-done.wav"
THEME="${THEME:-Grok Build — Signal Forge}"

if [[ ! -f "$VSIX" ]]; then
  echo "Missing $VSIX" >&2
  exit 1
fi
if [[ ! -f "$SOUND_SRC" ]]; then
  echo "Missing $SOUND_SRC" >&2
  exit 1
fi

case "$(uname -s)" in
  Darwin)
    CURSOR_USER="$HOME/Library/Application Support/Cursor/User"
    ;;
  Linux)
    CURSOR_USER="$HOME/.config/Cursor/User"
    ;;
  MINGW*|MSYS*|CYGWIN*)
    CURSOR_USER="${APPDATA:-$HOME/AppData/Roaming}/Cursor/User"
    ;;
  *)
    echo "Unsupported OS; set CURSOR_USER to your Cursor User folder and re-run." >&2
    exit 1
    ;;
esac

mkdir -p "$CURSOR_USER/grok-build"
SOUND_DST="$CURSOR_USER/grok-build/agent-done.wav"
cp -f "$SOUND_SRC" "$SOUND_DST"

CURSOR_BIN=""
for c in cursor grok code; do
  if command -v "$c" >/dev/null 2>&1; then
    CURSOR_BIN="$c"
    break
  fi
done
if [[ -n "$CURSOR_BIN" ]]; then
  echo "Installing extension via $CURSOR_BIN ..."
  "$CURSOR_BIN" --install-extension "$VSIX" --force
else
  echo "No cursor/grok/code CLI on PATH. Install the VSIX manually:"
  echo "  Extensions → ⋯ → Install from VSIX… → $VSIX"
fi

SETTINGS="$CURSOR_USER/settings.json"
mkdir -p "$CURSOR_USER"
python3 - "$SETTINGS" "$THEME" "$SOUND_DST" <<'PY'
import json, os, sys

path, theme, sound = sys.argv[1:4]
data = {}
if os.path.isfile(path):
    with open(path, encoding="utf-8") as f:
        raw = f.read().strip()
        if raw:
            data = json.loads(raw)

data["workbench.colorTheme"] = theme
data["cursor.composer.shouldChimeAfterChatFinishes"] = True
data["cursor.customCompletionSound"] = sound
# Some builds use the cursorai.* prefix for the same setting.
data["cursorai.customCompletionSound"] = sound

# Best-effort aliases used across Cursor versions (ignored if unknown).
data.setdefault("cursor.agent.notifyOnCompletion", True)
data.setdefault("cursor.chat.notifyOnFinish", True)

with open(path, "w", encoding="utf-8") as f:
    json.dump(data, f, indent=2)
    f.write("\n")

print(f"Updated {path}")
print(f"  workbench.colorTheme = {theme!r}")
print(f"  cursor.composer.shouldChimeAfterChatFinishes = true")
print(f"  cursor.customCompletionSound = {sound!r}")
print(f"  cursorai.customCompletionSound = {sound!r}")
PY

echo ""
echo "Done. Quit and reopen Grok Build (or run: Developer: Reload Window)."
echo "Other theme: THEME='Grok Build — Ember Circuit' $ROOT/install.sh"