#!/usr/bin/env python3
"""Color temperature popup: toggle switch + drag slider on one row.

Launched from the swaync control center. The toggle starts/stops a single
gammastep daemon (wayland method, day=night=slider value, no fade so changes
apply instantly on slider release). State (temp + enabled) lives in
~/.local/state/gammastep-{temp,enabled}.
"""
import os
import subprocess
import sys

import gi
gi.require_version("Gtk", "3.0")
from gi.repository import Gtk, GLib

STATE_DIR = os.path.expanduser("~/.local/state")
TEMP_FILE = os.path.join(STATE_DIR, "gammastep-temp")
ENABLED_FILE = os.path.join(STATE_DIR, "gammastep-enabled")
TEMP_MIN, TEMP_MAX, TEMP_DEFAULT = 1000, 6500, 4500


def read_temp() -> int:
    try:
        with open(TEMP_FILE) as f:
            return max(TEMP_MIN, min(TEMP_MAX, int(float(f.read().strip()))))
    except Exception:
        return TEMP_DEFAULT


def write_temp(v: int) -> None:
    os.makedirs(STATE_DIR, exist_ok=True)
    with open(TEMP_FILE, "w") as f:
        f.write(str(v))


def kill_daemon() -> None:
    subprocess.run(["pkill", "-9", "-x", "gammastep"],
                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def start_daemon(temp: int) -> None:
    kill_daemon()
    GLib.timeout_add(300, _start_daemon_delayed, temp)
    return False


def _start_daemon_delayed(temp: int) -> bool:
    subprocess.Popen(
        ["gammastep", "-m", "wayland", "-l", "manual:25.0478:121.5319",
         "-r", "-t", f"{temp}:{temp}"],
        stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL, start_new_session=True)
    return False


def apply_temp(temp: int) -> None:
    write_temp(temp)
    if os.path.exists(ENABLED_FILE):
        start_daemon(temp)


class TempPopup(Gtk.Window):
    def __init__(self):
        super().__init__(title="Color Temperature")
        # GtkScale/GtkSwitch can emit signals during realization/show;
        # ignore them until initial state is synced in main().
        self._ready = False
        self.set_border_width(14)
        self.set_resizable(False)

        css = Gtk.CssProvider()
        css.load_from_data(b"""
            window { background-color: rgba(24, 24, 24, 0.97); }
            label { color: #e6e6e6; font-family: "Maple Mono NF CN"; }
            scale { min-width: 240px; }
        """)
        Gtk.StyleContext.add_provider_for_screen(
            self.get_screen(), css, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION)

        enabled = os.path.exists(ENABLED_FILE)

        self.switch = Gtk.Switch()
        self.switch.set_active(enabled)

        self.scale = Gtk.Scale.new_with_range(
            Gtk.Orientation.HORIZONTAL, TEMP_MIN, TEMP_MAX, 10)
        self.scale.set_value(read_temp())
        self.scale.set_draw_value(False)
        self.scale.set_sensitive(enabled)
        self.scale.set_hexpand(True)

        self.value_label = Gtk.Label()
        self.value_label.set_text(f"{int(self.scale.get_value())}K")

        row = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=12)
        row.pack_start(self.switch, False, False, 0)
        row.pack_start(self.scale, True, True, 0)
        row.pack_end(self.value_label, False, False, 0)
        self.add(row)

        self.switch.connect("state-set", self.on_toggle)
        self.scale.connect("value-changed", self.on_value_changed)
        self.scale.connect("button-release-event", self.on_released)

    def on_toggle(self, _switch, state) -> bool:
        if not self._ready:
            return False
        os.makedirs(STATE_DIR, exist_ok=True)
        if state:
            open(ENABLED_FILE, "w").close()
            self.scale.set_sensitive(True)
            start_daemon(int(self.scale.get_value()))
        else:
            try:
                os.remove(ENABLED_FILE)
            except FileNotFoundError:
                pass
            self.scale.set_sensitive(False)
            kill_daemon()
        return False

    def on_value_changed(self, scale) -> None:
        if self._ready:
            self.value_label.set_text(f"{int(scale.get_value())}K")

    def on_released(self, _scale, _event) -> bool:
        if not self._ready:
            return False
        apply_temp(int(self.scale.get_value()))
        return False


def main() -> int:
    # Single instance: bail out if a popup is already running.
    lock_path = os.path.join(STATE_DIR, "gammastep-popup.lock")
    os.makedirs(STATE_DIR, exist_ok=True)
    lock_fd = os.open(lock_path, os.O_CREAT | os.O_RDWR)
    import fcntl
    try:
        fcntl.flock(lock_fd, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except OSError:
        return 0

    win = TempPopup()
    win.connect("destroy", Gtk.main_quit)
    win.show_all()
    # Sync initial states now that GtkScale's adjustment has settled.
    win.switch.set_active(os.path.exists(ENABLED_FILE))
    win.scale.set_value(read_temp())
    win.value_label.set_text(f"{int(win.scale.get_value())}K")
    win.scale.set_sensitive(os.path.exists(ENABLED_FILE))
    win._ready = True
    Gtk.main()
    return 0


if __name__ == "__main__":
    sys.exit(main())
