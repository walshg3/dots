#!/usr/bin/env bash
# Link the files under home/ into $HOME. Safe to re-run.
set -euo pipefail
repo="$(cd "$(dirname "$0")" && pwd)"
items=(
  .aliases .zshenv .zshrc
  .gitconfig .gitconfig.functions .gitignore_global
  .Brewfile .hammerspoon
  .config/kitty .config/cava/config
  .local/bin/helper
)
for rel in "${items[@]}"; do
  src="$repo/home/$rel"; dst="$HOME/$rel"
  if [ -e "$dst" ] && [ ! -L "$dst" ]; then
    echo "skip $rel: a real file or folder is already there" >&2
    continue
  fi
  mkdir -p "$(dirname "$dst")"
  ln -sfn "$src" "$dst"
  echo "linked $rel"
done
