#!/bin/sh
# Print JSON for the waybar bluetooth drawer child (return-type: json):
# - controller powered off / blocked / absent: empty text, so the drawer
#   child collapses together with the (hidden) leader icon
# - powered on, nothing connected: "Not connected" (dimmed via CSS class)
# - connected: device aliases, comma separated

if ! timeout 3 bluetoothctl show 2>/dev/null | grep -q 'Powered: yes'; then
  printf '{"text":""}\n'
  exit 0
fi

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
