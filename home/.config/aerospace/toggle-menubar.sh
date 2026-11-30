#!/bin/bash
# Swap SketchyBar for the macOS menu bar, and back.
# Bound to alt-shift-backslash in aerospace.toml.
#   Bar showing   -> hide SketchyBar, pin the macOS menu bar (auto-hide off)
#   Bar hidden    -> restore auto-hide, show SketchyBar again
# Auto-hide is flipped through System Events so it applies live; the first
# run asks once for AeroSpace to control System Events.

SB=/opt/homebrew/opt/sketchybar/bin/sketchybar

set_autohide() {
  /usr/bin/osascript -e "tell application \"System Events\" to tell dock preferences to set autohide menu bar to $1" >/dev/null 2>&1
}

if "$SB" --query bar 2>/dev/null | grep -q '"hidden": *"on"'; then
  set_autohide true
  "$SB" --bar hidden=off
else
  "$SB" --bar hidden=on
  set_autohide false
fi
exit 0
