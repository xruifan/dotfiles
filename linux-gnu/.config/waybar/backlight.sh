#!/bin/sh
# Print backlight percent as JSON lines for waybar custom module (interval=0).
# Prints nothing when no backlight device exists (e.g. desktop), so the
# module renders empty and stays invisible there. Polls every 0.25s and
# only prints when the value changes, so updates feel instant.
prev=""
while true; do
  out=""
  for d in /sys/class/backlight/*; do
    [ -e "$d/brightness" ] || continue
    max=$(cat "$d/max_brightness" 2>/dev/null)
    [ -n "$max" ] && [ "$max" -gt 0 ] 2>/dev/null || continue
    cur=$(cat "$d/brightness")
    pct=$((cur * 100 / max))
    if [ "$pct" -lt 50 ]; then
      icon=$(printf '\U000F00DF')
    else
      icon=$(printf '\U000F00E0')
    fi
    out=$(printf '{"text":"%s %s%%"}' "$icon" "$pct")
    break
  done
  if [ "$out" != "$prev" ]; then
    printf '%s\n' "$out"
    prev="$out"
  fi
  sleep 0.25
done
