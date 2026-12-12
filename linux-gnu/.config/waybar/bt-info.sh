#!/bin/sh
# Print JSON for the waybar bluetooth drawer child (return-type: json):
# the aliases of connected devices, or "Not connected" tagged with the
# not-connected class so CSS can dim it like the leader icon.

devices=$(timeout 3 bluetoothctl devices Connected 2>/dev/null \
  | sed -n 's/^Device [0-9A-Fa-f:]\{17\} //p' \
  | paste -sd, -)

json_escape() {
  printf '%s' "$1" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g'
}

if [ -n "$devices" ]; then
  printf '{"text":"%s"}\n' "$(json_escape "$devices")"
else
  printf '{"text":"Not connected","class":"not-connected"}\n'
fi
