# Grok Build color themes

Two dark editor themes packaged as a local VS Code extension (works in Grok Build’s IDE).

| Theme | Vibe |
| --- | --- |
| **Signal Forge** | Charcoal void, electric cyan accents, cool syntax — built for long agent sessions. |
| **Ember Circuit** | Warm graphite, amber and violet highlights — expressive but easy on the eyes. |

## One-shot install (themes + completion sound)

On your Mac (or Linux), open Terminal in Grok Build or on your desk and run:

```bash
bash "/path/to/your/personal-store/grok-build-themes/install.sh"
```

In Grok Build, your **personal store** syncs from cloud; the folder is usually available under Cursor’s personal store mount. If you only have this repo via chat, copy the whole `grok-build-themes` folder anywhere local and point the script at it.

The script will:

1. Install `grok-build-themes-local-1.0.0.vsix` (if `cursor`, `grok`, or `code` is on your PATH).
2. Set **Grok Build — Signal Forge** as the color theme (override with `THEME='Grok Build — Ember Circuit'`).
3. Turn on **Completion sound** (`cursor.composer.shouldChimeAfterChatFinishes`).
4. Copy `sounds/agent-done.wav` into your Cursor user folder and set `cursor.customCompletionSound` to that path.

Then **Developer: Reload Window** (or quit and reopen Grok Build).

## Install in Grok Build (manual)

**From the VSIX (easiest)**

1. Copy `grok-build-themes-local-1.0.0.vsix` from this folder to your machine.
2. Open the **IDE** (command palette → **Open IDE** if you are in the Agents window).
3. Extensions view → **⋯** menu → **Install from VSIX…** → select the file.
4. Reload if prompted.
5. `Cmd+Shift+P` → **Preferences: Color Theme** → pick **Grok Build — Signal Forge** or **Grok Build — Ember Circuit**.

**From this folder**

1. Open the **IDE**.
2. `Cmd+Shift+P` / `Ctrl+Shift+P` → **Developer: Install Extension from Location…**
3. Choose this `grok-build-themes` directory (the one that contains `package.json`).
4. Reload, then choose a theme as above.

## Install from terminal (optional)

If the `cursor` or `code` CLI is on your PATH:

```bash
cursor --install-extension /path/to/grok-build-themes
```

Use the absolute path to this directory on your machine (after you copy it out of the agent store if needed).

## Completion sound only

If you installed the theme by hand, still run `install.sh` for settings + `agent-done.wav`, or in **Cursor Settings → General → Notifications** enable **Completion sound** and **Browse** to `sounds/agent-done.wav` (after copying it into `~/Library/Application Support/Cursor/User/grok-build/` on macOS).

## Files

- `install.sh` — local one-shot installer (themes + chime).
- `sounds/agent-done.wav` — short two-note PCM chime for custom completion sound.
- `grok-build-themes-local-1.0.0.vsix` — packaged extension.
- `package.json` — extension manifest (both themes).
- `themes/signal-forge-color-theme.json`
- `themes/ember-circuit-color-theme.json`

You can edit the JSON files and reload the window to iterate on colors.