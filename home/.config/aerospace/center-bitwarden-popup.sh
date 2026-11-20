#!/usr/bin/env bash
# Center Dia's untitled Bitwarden extension window on the screen where it opened.

set -u

# Give Dia a moment to finish exposing the popup through macOS Accessibility.
sleep 0.15

/usr/bin/osascript -l JavaScript >/dev/null 2>&1 <<'JAVASCRIPT' &
ObjC.import("AppKit");

const systemEvents = Application("System Events");
const dia = systemEvents.processes.byName("Dia");
const popup = dia.windows().find(window => window.name() === "");

if (popup) {
  const screens = $.NSScreen.screens.js;
  const mouse = $.NSEvent.mouseLocation;
  const screen = screens.find(candidate =>
    $.NSMouseInRect(mouse, candidate.frame, false)
  ) || $.NSScreen.mainScreen;
  const visibleFrame = screen.visibleFrame;
  const mainScreenHeight = screens[0].frame.size.height;
  const popupSize = popup.size();

  const x = Math.round(
    visibleFrame.origin.x + (visibleFrame.size.width - popupSize[0]) / 2
  );
  const y = Math.round(
    mainScreenHeight -
      (visibleFrame.origin.y + visibleFrame.size.height) +
      (visibleFrame.size.height - popupSize[1]) / 2
  );

  popup.position.set([x, y]);
}
JAVASCRIPT

osascript_pid=$!
(
  sleep 5
  kill "$osascript_pid" 2>/dev/null || true
) &
watchdog_pid=$!

wait "$osascript_pid" 2>/dev/null || true
kill "$watchdog_pid" 2>/dev/null || true
wait "$watchdog_pid" 2>/dev/null || true
