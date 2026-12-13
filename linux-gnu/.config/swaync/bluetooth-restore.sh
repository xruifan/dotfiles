#!/bin/sh
# Restore Bluetooth power at login, but only if it was left on
# (enabled flag present, maintained by the swaync Bluetooth toggle).
[ -f "$HOME/.local/state/bluetooth-enabled" ] || exit 0
rfkill unblock bluetooth 2>/dev/null
for _ in 1 2 3 4 5 6 7 8 9 10; do
  bluetoothctl power on >/dev/null 2>&1 && exit 0
  sleep 1
done
