#!/usr/bin/env bash
# Link the files under home/ into $HOME. Safe to re-run.
# FORCE=1 ./link.sh renames real files in the way to <name>.pre-dots first.
set -euo pipefail
repo="$(cd "$(dirname "$0")" && pwd)"
items=(
  AGENTS.md .aliases .zshenv .zshrc .zsh/catppuccin_mocha-zsh-syntax-highlighting.zsh
  .zsh/catppuccin_frappe-zsh-syntax-highlighting.zsh
  .zsh/catppuccin_latte-zsh-syntax-highlighting.zsh
  .zsh/catppuccin_macchiato-zsh-syntax-highlighting.zsh
  .gitconfig .gitconfig.functions .gitignore_global .config/git/ignore
  .Brewfile .hammerspoon .tmux.conf .chromaterm.yml
  .config/aerospace .config/ghostty/config .config/starship.toml .config/grc.zsh
  .config/nvim .config/btop/btop.conf .config/fastfetch/config.conf .config/fastfetch/config.jsonc
  .config/cmux/cmux.json .config/cmux/settings.json .config/rex/init.lua
  .config/herdr/config.toml .config/lazygit/config.yml .config/gh/config.yml
  .config/cava/config .claude/settings.json .claude/statusline-command.sh
  .claude/CLAUDE.md .claude/hooks/block-broad-kill.py .codex/hooks.json .codex/AGENTS.md
  .local/bin/helper .local/bin/tmux-reap .local/bin/prune-detached-tmux .local/bin/fastfetch
  .local/bin/terminal-notmux .local/bin/notmux.command .local/bin/color-tests
)
for portrait in "$repo"/home/.config/fastfetch/*-portrait.png; do
  [ -f "$portrait" ] && items+=("${portrait#"$repo/home/"}")
done
for rel in "${items[@]}"; do
  src="$repo/home/$rel"; dst="$HOME/$rel"
  if [ -e "$dst" ] && [ ! -L "$dst" ]; then
    if [ "${FORCE:-}" = 1 ]; then
      mv "$dst" "$dst.pre-dots"
      echo "moved existing $rel to $rel.pre-dots"
    else
      echo "skip $rel: a real file or folder is already there (FORCE=1 moves it aside)" >&2
      continue
    fi
  fi
  mkdir -p "$(dirname "$dst")"
  ln -sfn "$src" "$dst"
  echo "linked $rel"
done
