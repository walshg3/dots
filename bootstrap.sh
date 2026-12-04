#!/usr/bin/env bash
# Set up a fresh Mac from this repo. Safe to re-run; each step skips work
# that is already done. Run from the repo: ./bootstrap.sh
set -euo pipefail
repo="$(cd "$(dirname "$0")" && pwd)"
step() { printf '\n==> %s\n' "$*"; }

step "Xcode Command Line Tools"
if ! xcode-select -p >/dev/null 2>&1; then
  xcode-select --install
  echo "Finish the Command Line Tools installer, then re-run ./bootstrap.sh"
  exit 1
fi

step "Homebrew"
if ! [ -x /opt/homebrew/bin/brew ]; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
eval "$(/opt/homebrew/bin/brew shellenv)"

step "Trust the third-party taps and formulae the Brewfile marks trusted"
# Homebrew refuses to load formulae and casks from untrusted taps. The Brewfile
# marks whole taps or single formulae `trusted: true` (felixkratz: only
# sketchybar and borders); trusting them here as well is a belt-and-braces step.
grep -E '^tap ".*trusted: true' "$repo/home/.Brewfile" | sed -E 's/^tap "([^"]+)".*/\1/' |
  while read -r tap; do
    brew tap "$tap" >/dev/null 2>&1 || true
    brew trust --tap "$tap" >/dev/null 2>&1 || echo "could not trust $tap" >&2
  done
grep -E '^brew "[^"/]+/[^"/]+/[^"]+".*trusted: true' "$repo/home/.Brewfile" | sed -E 's/^brew "([^"]+)".*/\1/' |
  while read -r formula; do
    brew tap "${formula%/*}" >/dev/null 2>&1 || true
    brew trust --formula "$formula" >/dev/null 2>&1 || echo "could not trust $formula" >&2
  done

step "Brewfile (long; mas apps need you signed in to the App Store)"
brew bundle install --file="$repo/home/.Brewfile" || \
  echo "Some Brewfile entries failed; re-run 'brew bundle --file=~/.Brewfile' later." >&2

step "oh-my-zsh and custom plugins"
if ! [ -d "$HOME/.oh-my-zsh" ]; then
  RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c \
    "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi
plugins_dir="$HOME/.oh-my-zsh/custom/plugins"
clone() { [ -d "$plugins_dir/$1" ] || git clone --depth 1 "$2" "$plugins_dir/$1"; }
clone fzf-tab https://github.com/Aloxaf/fzf-tab.git
clone zsh-autosuggestions https://github.com/zsh-users/zsh-autosuggestions
clone zsh-ssh https://github.com/sunlei/zsh-ssh

step "Link dotfiles"
# oh-my-zsh's installer may have written a ~/.zshrc; move it aside.
if [ -f "$HOME/.zshrc" ] && [ ! -L "$HOME/.zshrc" ]; then mv "$HOME/.zshrc" "$HOME/.zshrc.pre-dots"; fi
# `gh auth login` writes its git credential helper to a real ~/.gitconfig.
# The tracked .gitconfig includes ~/.gitconfig.local, so keep it there.
if [ -f "$HOME/.gitconfig" ] && [ ! -L "$HOME/.gitconfig" ]; then
  if [ -e "$HOME/.gitconfig.local" ]; then
    mv "$HOME/.gitconfig" "$HOME/.gitconfig.pre-dots"
  else
    mv "$HOME/.gitconfig" "$HOME/.gitconfig.local"
  fi
fi
"$repo/link.sh"

step "sketchybar config"
if ! [ -d "$HOME/.config/sketchybar/.git" ]; then
  git clone https://github.com/walshg3/sketchybar-islands.git "$HOME/.config/sketchybar" || \
    echo "sketchybar clone failed; re-run ./bootstrap.sh once the network is up." >&2
fi
# launchd owns sketchybar (AeroSpace only starts borders).
brew services start sketchybar >/dev/null 2>&1 || echo "could not start the sketchybar service" >&2

step "Done"
cat <<'MSG'
Next: finish step 4 of the New Mac runbook in README.md (SbarLua and the app font), then run ./macos.sh and follow "After bootstrap".
MSG
