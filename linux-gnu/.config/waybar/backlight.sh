#!/bin/sh
# Print backlight percent as JSON for waybar custom module.
# Prints nothing when no backlight device exists (e.g. desktop), so the
# module renders empty and stays invisible there.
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
  printf '{"text":"%s %s%%"}' "$icon" "$pct"
  exit 0
done
