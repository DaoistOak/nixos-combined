#!/usr/bin/env bash
# Invert trackpad scroll direction for i3 session.
# Uses xinput to find the trackpad and set its scroll method to invert.
set -euo pipefail

for id in $(xinput list --id-only 2>/dev/null); do
  name="$(xinput list --name --id "$id" 2>/dev/null || true)"
  case "$name" in
    *Touchpad*|*trackpad*|*Trackpad*)
      xinput set-prop "$id" "libinput Scroll Method Enabled" 0 0 1 2>/dev/null || true
      xinput set-prop "$id" "Synaptics Scroll Direction" 1 2>/dev/null || true
      ;;
  esac
done
