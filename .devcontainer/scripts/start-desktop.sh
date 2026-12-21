#!/usr/bin/env bash
D="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; CFG="$D/../config"
P=/workspaces/persistent-data
. "$CFG/defaults.env"; [ -f "$P/lite.env" ] && . "$P/lite.env"
export DISPLAY=:1 XDG_RUNTIME_DIR="/tmp/runtime-$(id -u)"
mkdir -p -m 700 "$XDG_RUNTIME_DIR"
export CHROME_MODE AUTOSTART_BROWSER

# ---- persistence: logins, settings, downloads, game data live in the workspace ----
link() { mkdir -p "$2"; if [ -e "$1" ] && [ ! -L "$1" ]; then cp -an "$1/." "$2/" 2>/dev/null; rm -rf "$1"; fi
         mkdir -p "$(dirname "$1")"; ln -sfn "$2" "$1"; }
link ~/.config/chromium "$P/browser/chromium"
link ~/Downloads        "$P/Downloads"
link ~/Uploads          "$P/Uploads"
link ~/.var             "$P/games/var"

# ---- audio: virtual sink, cheapest resampler ----
if ! pulseaudio --check 2>/dev/null; then
  pulseaudio --start --exit-idle-time=-1 --resample-method=trivial --log-target=null -n \
    -L "module-native-protocol-unix auth-anonymous=1" \
    -L "module-null-sink sink_name=desk rate=24000 sink_properties=device.description=desk"
  sleep 1; pactl set-default-sink desk 2>/dev/null
fi

# ---- openbox: no compositor, no animations ----
mkdir -p ~/.config/openbox
cp "$CFG/openbox/autostart" "$CFG/openbox/menu.xml" ~/.config/openbox/
sed 's#<animateIconify>yes#<animateIconify>no#' /etc/xdg/openbox/rc.xml > ~/.config/openbox/rc.xml 2>/dev/null

# ---- KasmVNC config ----
W="${RES%x*}"; H="${RES#*x}"
mkdir -p ~/.vnc
cat > ~/.vnc/kasmvnc.yaml <<YML
desktop:
  resolution:
    width: $W
    height: $H
network:
  protocol: http
  interface: 0.0.0.0
  websocket_port: 6901
  ssl:
    require_ssl: false
data_loss_prevention:
  clipboard:
    server_to_client:
      enabled: true
    client_to_server:
      enabled: true
encoding:
  max_frame_rate: $FPS
  rect_encoding_mode:
    min_quality: $QMIN
    max_quality: $QMAX
    rectangle_compress_threads: 2
runtime_configuration:
  allow_client_to_override_kasm_server_settings: true
YML
cat > ~/.vnc/xstartup <<'XS'
#!/bin/sh
exec dbus-launch --exit-with-session openbox-session
XS
chmod +x ~/.vnc/xstartup
printf 'desk\ndesk\n' | vncpasswd -u "$(id -un)" -w -o >/dev/null 2>&1

# ---- (re)start display ----
pkill -f audio-server.py; pkill -f focus-boost.sh
vncserver -kill :1 >/dev/null 2>&1; rm -f /tmp/.X1-lock /tmp/.X11-unix/X1
vncserver :1 -geometry "$RES" -depth "$DEPTH" -websocketPort 6901 -interface 0.0.0.0 -disableBasicAuth
for i in $(seq 40); do (ss -ltn 2>/dev/null || netstat -ltn) | grep -q ':6901 ' && break; sleep 0.5; done

setsid nohup python3 "$D/audio-server.py" >/dev/null 2>&1 &
setsid nohup bash "$D/focus-boost.sh" >/dev/null 2>&1 &
setsid nohup bash "$D/install-sober.sh" >/tmp/sober.log 2>&1 &
echo "[start] display $RES @ ${FPS}fps depth $DEPTH"
