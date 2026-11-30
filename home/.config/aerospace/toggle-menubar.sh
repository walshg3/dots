#!/bin/bash
# Swap SketchyBar for the macOS menu bar, and back.
# Bound to alt-shift-backslash in aerospace.toml.
#   Bar showing -> hide SketchyBar, pin the macOS menu bar (auto-hide off)
#   Bar hidden  -> restore auto-hide, show SketchyBar again
# A pinned menu bar makes macOS reserve its own strip, so AeroSpace's 55pt
# top gap (room for SketchyBar on external monitors) would leave a big empty
# band under it. The gap is dropped to 10 while the menu bar is pinned and
# restored afterwards. Auto-hide is flipped through System Events so it
# applies live; the first run asks once for AeroSpace to control System Events.

SB=/opt/homebrew/opt/sketchybar/bin/sketchybar
AS=/opt/homebrew/bin/aerospace
CFG="$HOME/.config/aerospace/aerospace.toml"
export BAR_GAP='outer.top =        [{monitor."built-in.*" = 10}, 55]'
export MENU_GAP='outer.top =        [{monitor."built-in.*" = 10}, 10] # menu bar pinned by toggle-menubar.sh'

set_autohide() {
  /usr/bin/osascript -e "tell application \"System Events\" to tell dock preferences to set autohide menu bar to $1" >/dev/null 2>&1
}

set_gap() { # $1 = from var name, $2 = to var name
  FROM="$1" TO="$2" /usr/bin/perl -pi -e 's/^\Q$ENV{$ENV{FROM}}\E$/$ENV{$ENV{TO}}/' "$CFG"
  "$AS" reload-config --no-gui >/dev/null 2>&1
}

if "$SB" --query bar 2>/dev/null | grep -q '"hidden": *"on"'; then
  set_gap MENU_GAP BAR_GAP
  set_autohide true
  "$SB" --bar hidden=off
else
  "$SB" --bar hidden=on
  set_autohide false
  set_gap BAR_GAP MENU_GAP
fi
exit 0
