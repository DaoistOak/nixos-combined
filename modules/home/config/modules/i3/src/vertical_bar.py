"""Small Catppuccin Macchiato + teal, 32px vertical i3 applet bar."""
import os
import subprocess
import gi

gi.require_version("Gtk", "3.0")
from gi.repository import Gtk, Gdk

APPLETS = os.environ.get("I3_ROFI_APPLETS", "i3-rofi-applets")


def run(cmd):
    subprocess.Popen(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def i3msg(payload):
    run(["i3-msg", "-t", payload])


class VerticalBar(Gtk.Window):
    def __init__(self):
        super().__init__(title="catppuccin-i3")
        self.set_name("catppuccin-i3")
        self.set_default_size(32, 600)
        self.set_position(Gtk.WindowPosition.CENTER)
        self.set_decorated(False)
        self.set_keep_above(True)
        self.set_skip_taskbar_hint(True)
        self.set_skip_pager_hint(True)

        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=4)
        self.add(box)

        # Workspace buttons.
        btn = Gtk.Button(label="1")
        btn.connect("clicked", lambda *_: i3msg("workspace number 1"))
        box.pack_start(btn, True, True, 0)

        btn = Gtk.Button(label="2")
        btn.connect("clicked", lambda *_: i3msg("workspace number 2"))
        box.pack_start(btn, True, True, 0)

        btn = Gtk.Button(label="3")
        btn.connect("clicked", lambda *_: i3msg("workspace number 3"))
        box.pack_start(btn, True, True, 0)

        # Applet launcher.
        applet = Gtk.Button(label="Apps")
        applet.connect("clicked", lambda *_: run([APPLETS, "apps"]))
        box.pack_start(applet, False, False, 0)

        self.show_all()

    def on_key_press(self, widget, event):
        if event.keyval == Gdk.KEY_Escape:
            Gtk.main_quit()


def main():
    win = VerticalBar()
    win.connect("destroy", Gtk.main_quit)
    win.connect("key-press-event", win.on_key_press)
    Gtk.main()


if __name__ == "__main__":
    main()
