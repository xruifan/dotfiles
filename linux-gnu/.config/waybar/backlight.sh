#!/bin/sh
# Print backlight percent as JSON lines for waybar custom module (interval=0).
# Prints nothing when no backlight device exists (e.g. desktop), so the
# module renders empty and stays invisible there. Event-driven via
# udevadm monitor (same mechanism as waybar's built-in backlight module):
# brightness changes emit kernel uevents, we recompute and print on change.
print_current() {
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
    printf '{"text":"%s %s%%"}\n' "$icon" "$pct"
    return 0
  done
  return 1
}

# Initial value, then recompute on every backlight uevent.
print_current
udevadm monitor --kernel --subsystem-match=backlight 2>/dev/null | while read -r _; do
  print_current
done
