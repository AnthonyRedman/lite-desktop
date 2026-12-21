#!/usr/bin/env bash
# Runs on every Codespace start (postStartCommand). Returns quickly; services run detached.
D="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; WS="$(cd "$D/../.." && pwd)"
LOG=/tmp/lite.log; : > "$LOG"
mkdir -p "$WS/.persistent-data"
sudo mkdir -p /workspaces
[ -e /workspaces/persistent-data ] || sudo ln -sfn "$WS/.persistent-data" /workspaces/persistent-data
for s in lite chromium-lite; do
  printf '#!/bin/sh\nexec bash "%s/%s" "$@"\n' "$D" "$s" | sudo tee /usr/local/bin/$s >/dev/null
  sudo chmod +x /usr/local/bin/$s
done
sudo bash "$D/system-tune.sh" >>"$LOG" 2>&1
bash "$D/start-desktop.sh" >>"$LOG" 2>&1
echo "Lite Desktop ready: open forwarded port 6901. Log: /tmp/lite.log"
