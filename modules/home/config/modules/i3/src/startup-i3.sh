#!/usr/bin/env bash
# i3-only startup. Keep Hyprland and other sessions untouched.
set -euo pipefail

wallpaper="@wallpaper@"
cursorPath="@cursorPath@"
cursorSize="@cursorSize@"
invertTrackpadScroll="@invertTrackpadScroll@"

# Set wallpaper.
if [ -f "$wallpaper" ]; then
  feh --bg-fill "$wallpaper" &
fi

# X cursor theme.
xsetroot -cursor_name left_ptr &

# Invert trackpad scroll if configured.
if [ -x "$invertTrackpadScroll" ]; then
  "$invertTrackpadScroll" &
fi

# Launch the vertical bar if available.
if command -v i3-vertical-bar >/dev/null 2>&1; then
  i3-vertical-bar &
fi

# Session/tray applets used by i3 bindings and the bar.
nm-applet --indicator &
copyq &
pavucontrol &

# i3-only input applet.
if command -v i3-rofi-applets >/dev/null 2>&1; then
  i3-rofi-applets &
fi
