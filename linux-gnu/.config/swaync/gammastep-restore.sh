#!/bin/sh
# Restore the gammastep daemon at login, but only if Night Light was
# left on (enabled flag present). Temp comes from the slider state file.
[ -f "$HOME/.local/state/gammastep-enabled" ] || exit 0
v=$(cat "$HOME/.local/state/gammastep-temp" 2>/dev/null || echo 4500)
case $v in *[!0-9]*|'') v=4500 ;; esac
setsid gammastep -r -t "$v:$v" >/dev/null 2>&1 &
