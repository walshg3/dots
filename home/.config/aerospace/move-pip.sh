#!/usr/bin/env bash
# Move any Picture-in-Picture windows onto the workspace AeroSpace just switched to.
# Wired from aerospace.toml exec-on-workspace-change (AEROSPACE_FOCUSED_WORKSPACE is set there).

set -u
focused="${AEROSPACE_FOCUSED_WORKSPACE:-}"
[[ -z "$focused" ]] && exit 0

/opt/homebrew/bin/aerospace list-windows --all \
  --format '%{window-id} %{window-title}' --json \
| /opt/homebrew/bin/jq -r '.[] | select(."window-title" | test("Picture[- ]in[- ]Picture"; "i")) | ."window-id"' \
| while read -r wid; do
    /opt/homebrew/bin/aerospace move-node-to-workspace --window-id "$wid" "$focused" 2>/dev/null || true
  done
