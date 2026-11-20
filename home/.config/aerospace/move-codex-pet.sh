#!/usr/bin/env bash
# Keep the Codex pet overlay visible on the active AeroSpace workspace.
# The pet appears to AeroSpace as the small floating Codex window; the main
# Codex window remains tiled because this only targets floating Codex windows.

set -u

aerospace_bin="/opt/homebrew/bin/aerospace"
jq_bin="/opt/homebrew/bin/jq"
lock_dir="${TMPDIR:-/tmp}/aerospace-move-codex-pet.lock"

# Workspace and focus hooks can fire together. Only one copy should access
# System Events at a time, or queued osascript processes can pile up.
mkdir "$lock_dir" 2>/dev/null || exit 0
trap 'rmdir "$lock_dir" 2>/dev/null || true' EXIT
trap 'exit 0' INT TERM

focused="${AEROSPACE_FOCUSED_WORKSPACE:-}"
if [[ -z "$focused" ]]; then
  focused="$("$aerospace_bin" list-workspaces --focused 2>/dev/null || true)"
fi
[[ -z "$focused" ]] && exit 0

"$aerospace_bin" list-windows --all \
  --format '%{window-id} %{app-bundle-id} %{app-name} %{window-title} %{window-layout}' \
  --json \
| "$jq_bin" -r '
    .[]
    | select(."app-bundle-id" == "com.openai.codex")
    | select(."app-name" == "Codex")
    | select(."window-title" == "Codex")
    | select(."window-layout" == "floating")
    | ."window-id"
  ' \
| while read -r wid; do
    "$aerospace_bin" layout --window-id "$wid" floating 2>/dev/null || true
    "$aerospace_bin" move-node-to-workspace --window-id "$wid" "$focused" 2>/dev/null || true
  done

# Put the small overlay window near the top of the visible screen. AeroSpace can
# move the window between workspaces, but the pet's pixel position is owned by
# the Electron overlay window itself.
osascript >/dev/null 2>&1 <<'APPLESCRIPT' &
tell application "System Events"
  if exists process "Codex" then
    tell process "Codex"
      repeat with candidateWindow in windows
        set windowSize to size of candidateWindow
        if (item 1 of windowSize) is less than 600 and (item 2 of windowSize) is less than 600 then
          set position of candidateWindow to {0, 0}
        end if
      end repeat
    end tell
  end if
end tell
APPLESCRIPT

osascript_pid=$!
(
  sleep 5
  kill "$osascript_pid" 2>/dev/null || true
) &
watchdog_pid=$!

wait "$osascript_pid" 2>/dev/null || true
kill "$watchdog_pid" 2>/dev/null || true
wait "$watchdog_pid" 2>/dev/null || true
