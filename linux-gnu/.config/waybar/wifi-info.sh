#!/bin/sh
# Print the current connection detail for the waybar network drawer:
# ESSID when on Wi-Fi, interface name when on Ethernet.
# Prints nothing when offline, so the drawer child renders empty.

essid=$(nmcli -t -f ACTIVE,SSID dev wifi 2>/dev/null | grep -m1 '^yes:' | cut -d: -f2-)
[ -n "$essid" ] && { printf '%s\n' "$essid"; exit 0; }

nmcli -t -f DEVICE,TYPE,STATE dev 2>/dev/null \
  | awk -F: '$2=="ethernet" && $3=="connected" { print $1; exit }'
