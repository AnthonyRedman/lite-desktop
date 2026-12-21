# Lite Desktop for GitHub Codespaces (2-core) - V1.0

Debian slim + KasmVNC + Openbox + Chromium + Sober, tuned for a free 2-core Codespace.

## Launch
1. Create a **private** repo, push this folder (git add . && git commit && git push).
2. Repo > Settings > Codespaces > **Set up prebuild** (branch main, trigger on push). This makes new Codespaces start in seconds.
3. Code > Codespaces > New codespace (pick the 2-core machine).
4. Port **6901** opens automatically = your desktop. Open port **4902** in a second tab and press "Enable audio".

## Controls
- Clipboard: allow the browser's clipboard prompt; sidebar (arrow on left edge) has a clipboard panel as fallback.
- Pointer lock: sidebar > Settings > enable Pointer Lock, then click inside the game.
- Files: drag files into the VS Code Explorer under `.persistent-data/Uploads`; the desktop sees them as `~/Uploads`. Downloads land in `~/Downloads` = `.persistent-data/Downloads` (right-click > Download in VS Code).
- Right-click the desktop for the menu (browser, Sober, terminal, resolution presets).
- Tuning: `lite status`, `lite res 1280x720`, `lite fps 24`, `lite quality 2 4`, `lite set CHROME_MODE=webgl`, then `lite restart`. Live FPS/quality: sidebar > Settings > Stream Quality.
- Logs: `/tmp/lite.log`, `/tmp/sober.log`.

## Notes
- Keep `.persistent-data/` out of git (already in .gitignore); it holds your logins.
- zRAM needs the host kernel module; if unavailable it falls back to a swapfile (see log).
- Roblox via lavapipe/llvmpipe on 2 CPU cores will be very slow; treat it as a benchmark.
