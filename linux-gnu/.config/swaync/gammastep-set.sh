#!/bin/sh
# swaync slider setter: $1 = target color temperature (may be float string)
# Stores the value; if enabled, restarts the single gammastep daemon at $v:$v.
v=$(printf '%.0f' "$1")
mkdir -p "$HOME/.local/state"
printf '%s' "$v" > "$HOME/.local/state/gammastep-temp"
if [ -f "$HOME/.local/state/gammastep-enabled" ]; then
  pkill -9 -x gammastep 2>/dev/null
  sleep 0.3
  setsid gammastep -m wayland -l manual:25.0478:121.5319 -r -t "$v:$v" >/dev/null 2>&1 &
fi
