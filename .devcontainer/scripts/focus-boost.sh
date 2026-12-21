#!/usr/bin/env bash
# Display server + window manager get high priority; the focused app gets a boost.
export DISPLAY=:1
tids_comm() { ps -eLo tid=,comm= | awk -v c="$1" '$2==c{print $1}'; }
tids_pg()   { ps -eLo tid=,pgid= | awk -v g="$1" '$2==g{print $1}'; }
rn() { local n=$1; shift; [ $# -gt 0 ] && sudo -n renice -n "$n" -p "$@" >/dev/null 2>&1; }
sleep 4
rn -6 $(tids_comm Xvnc); rn -3 $(tids_comm openbox); rn -3 $(tids_comm pulseaudio)
rn 10 $(tids_comm xterm) $(tids_comm htop)
last=""
while sleep 4; do
  wid=$(xdotool getwindowfocus 2>/dev/null) || continue
  pid=$(xdotool getwindowpid "$wid" 2>/dev/null) || continue
  pg=$(ps -o pgid= -p "$pid" 2>/dev/null | tr -d ' '); [ -z "$pg" ] && continue
  [ "$pg" = "$last" ] && continue
  [ -n "$last" ] && rn 0 $(tids_pg "$last")
  rn -4 $(tids_pg "$pg"); last=$pg
done
