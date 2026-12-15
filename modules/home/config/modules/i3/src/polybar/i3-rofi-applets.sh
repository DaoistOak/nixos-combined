#!/usr/bin/env bash
# i3-rofi-applets: small rofi-based applet menu for i3 session.
# Modes: apps|run|windows|calendar|volume|network|bluetooth|power|system
set -euo pipefail

rofiTheme="@rofiTheme@"
rofiScripts="@rofiScripts@"

mode="${1:-apps}"

case "$mode" in
  apps)
    rofi -show drun -theme "$rofiTheme"
    ;;
  run)
    rofi -show run -theme "$rofiTheme"
    ;;
  windows)
    rofi -show window -theme "$rofiTheme"
    ;;
  calendar)
    rofi -show calendar -theme "$rofiTheme"
    ;;
  volume)
    pavucontrol &
    ;;
  network)
    nm-connection-editor &
    ;;
  bluetooth)
    "$rofiScripts/bluetooth.sh"
    ;;
  power)
    rofi -show power-menu -modi "power-menu:rofi-power-menu" -theme "$rofiTheme"
    ;;
  system)
    rofi -show power-menu -modi "power-menu:rofi-power-menu --choices=logout" -theme "$rofiTheme"
    ;;
  *)
    printf 'usage: i3-rofi-applets apps|run|windows|calendar|volume|network|bluetooth|power|system\n' >&2
    exit 1
    ;;
esac
