# dots

My macOS dotfiles. Paths and the runbook assume my own account (`gregwalsh`), so read before running anything; the configs themselves are free to borrow.

AeroSpace, borders, Ghostty, LazyVim and the rest, with the [SketchyBar Islands](https://github.com/walshg3/sketchybar-islands) bar on top:

![workspace 1, Hermes Agent Desktop](https://raw.githubusercontent.com/walshg3/sketchybar-islands/main/screenshots/desktop-workspace-1.png)
![workspace 5, T3 Code](https://raw.githubusercontent.com/walshg3/sketchybar-islands/main/screenshots/desktop-workspace-5-t3code.png)
![workspace T, Ghostty](https://raw.githubusercontent.com/walshg3/sketchybar-islands/main/screenshots/desktop-workspace-t-ghostty.png)

## Layout

`home/` mirrors `$HOME`. `./link.sh` symlinks each item into place and is safe to re-run. It skips anything that already exists as a real file or folder; `FORCE=1 ./link.sh` renames those to `<name>.pre-dots` and links anyway.

`./bootstrap.sh` sets up a fresh Mac: Command Line Tools, Homebrew, the Brewfile, oh-my-zsh and its custom plugins, `link.sh`, and the sketchybar config clone.

`./macos.sh` applies system preferences (Dock, Finder, keyboard, trackpad, hot corners, screenshots, and turns off the Mission Control Space-switching shortcuts that clash with AeroSpace). `./macos.sh --check` lists settings that differ without changing anything.

Tracked:

- Shell: `.zshrc`, `.zshenv`, `.aliases`, `.zsh/catppuccin_*` (syntax-highlighting themes), `.config/grc.zsh`, `.config/starship.toml`, `.tmux.conf`, `.chromaterm.yml`
- Git: `.gitconfig`, `.gitconfig.functions`, `.gitignore_global`, `.config/git/ignore`
- Desktop: `.hammerspoon/`, `.config/aerospace/`, `.config/ghostty/config`, `.config/cmux/`, `.config/rex/init.lua`
- Tools: `.config/nvim/` (LazyVim), `.config/btop/btop.conf`, `.config/fastfetch/` (config and the portraits `.local/bin/fastfetch` rotates through), `.config/herdr/config.toml`, `.config/lazygit/config.yml`, `.config/gh/config.yml`, `.config/cava/config`
- Agents: `.claude/settings.json`, `.claude/CLAUDE.md`, `.claude/statusline-command.sh`, `.claude/hooks/block-broad-kill.py` (Claude Code), `.codex/hooks.json` (Codex hooks; both agents' hooks feed the SketchyBar agent indicator)
- Scripts: `.local/bin/helper`, `tmux-reap`, `prune-detached-tmux`, `terminal-notmux`, `notmux.command`, `fastfetch`, `color-tests/`
- Packages: `.Brewfile` (formulae, casks, Mac App Store apps, VS Code extensions)

Where a tool keeps state next to its config (herdr, lazygit, gh, btop), only the config file is linked.

## New Mac runbook

Create the new Mac's account with the short name `gregwalsh`: `.gitconfig` points `user.signingkey` at `/Users/gregwalsh/.ssh/id_ed25519.pub`.

1. Sign in to iCloud and the App Store (the Brewfile installs `mas` apps).
2. Copy the private files listed below from the old Mac.
3. Install the tools and clone over HTTPS with gh (the ed25519 key is a signing key, not a GitHub auth key; signing in with gh also sets up git pushes):
   ```sh
   xcode-select --install          # wait for it to finish
   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
   eval "$(/opt/homebrew/bin/brew shellenv)"
   brew install gh
   gh auth login                   # GitHub.com, HTTPS, yes to "authenticate Git"
   gh repo clone walshg3/dots ~/git/dots
   ```
4. `cd ~/git/dots && ./bootstrap.sh`. Run it before opening Ghostty, AeroSpace and the others, so they don't write default configs first. If they already did, `FORCE=1 ./link.sh`. Bootstrap moves the `~/.gitconfig` that `gh auth login` wrote to `~/.gitconfig.local`, which the tracked `.gitconfig` includes, so the gh credential helper keeps working.
5. `./macos.sh`, then log out and back in.
6. Open a new terminal and check that zsh starts without errors.
7. Finish the "After bootstrap" list.

## Private files to copy by hand

Not in the repo on purpose. AirDrop or an encrypted disk, never a commit.

- `~/.ssh/` (keys, `config`, `allowed_signers`). `.gitconfig` signs every commit with `~/.ssh/id_ed25519.pub`, so commits fail until this is in place. Then `chmod 700 ~/.ssh && chmod 600 ~/.ssh/id_*` (leave `.pub` files readable).
- `~/.zshenv.local`: tokens and machine-only env, sourced by `.zshenv`.
- `~/.config/secrets/`
- `~/.wakatime.cfg`
- Optional: `~/.histfile` (shell history).

## After bootstrap

- launchd runs SketchyBar (bootstrap starts the brew service); AeroSpace starts borders.
- Grant Accessibility (and Screen Recording where asked) to AeroSpace, Hammerspoon, Raycast, sketchybar and borders, and Full Disk Access to sketchybar for the Messages unread badge.
- Raycast: export settings and data from Raycast's settings on the old Mac and import the file here.
- Obsidian vault and `~/git/Agents-Wiki`: these are not git repos; copy or sync them.
- Claude Code: copy `~/.claude.json`, and from `~/.claude/`: `agents/`, `skills/`, `plugins/` and `projects/` (per-project memory). `settings.json`, `CLAUDE.md` and the kill hook are linked from this repo; the rest of `~/.claude` is cache and history.
- Codex: start `codex` and run `/hooks` to trust the linked hooks. Trust lives in `~/.codex/config.toml`, which is not tracked.
- Spicetify: run `spicetify backup apply` after Spotify is installed.
- `~/.local/bin/claude`, `t3`, `agy`, `fix-storage` and `hermes*` come from their own installers, not this repo.

## Updating the Brewfile

```sh
brew bundle dump --force --file=~/.Brewfile
```

Then re-add the block at the bottom of the Brewfile: formulae from third-party taps that are not trusted are left out of the dump. Taps and formulae marked `trusted: true` are trusted on install; from felixkratz/formulae only sketchybar and borders are trusted, not the whole tap.

## Not tracked on purpose

- `~/.config/spicetify`: managed by spicetify itself.
- `~/.config/sketchybar`: its own repo, https://github.com/walshg3/sketchybar-islands (cloned by `bootstrap.sh`).
- Anything holding tokens. `.gitignore` blocks the usual file names; check before adding new config folders.
