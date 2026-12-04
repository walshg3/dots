# dots

My macOS dotfiles. They are built for my own Mac, so read the scripts before you run them on yours.

![workspace 1, Hermes Agent Desktop](screenshots/desktop-workspace-1.png)
![workspace 5, T3 Code](screenshots/desktop-workspace-5-t3code.png)
![workspace T, Ghostty](screenshots/desktop-workspace-t-ghostty.png)

- Window manager: AeroSpace, with borders
- Bar: [SketchyBar Islands](https://github.com/walshg3/sketchybar-islands), kept in its own repo
- Terminal: Ghostty, zsh with oh-my-zsh and Starship, tmux
- Editor: Neovim with LazyVim
- Theme: Catppuccin
- Also: Hammerspoon, and Claude Code and Codex hooks that feed the SketchyBar agent indicator

## How it works

[`home/`](home/) mirrors `$HOME`.

| Script | What it does |
| --- | --- |
| `./bootstrap.sh` | Sets up a fresh Mac: Command Line Tools, Homebrew, the Brewfile, oh-my-zsh, the links and the SketchyBar clone. Safe to re-run. |
| `./link.sh` | Symlinks the files and folders it lists from `home/` into `$HOME`. It skips real ones in the way; `FORCE=1 ./link.sh` moves them to `<name>.pre-dots` first. |
| `./macos.sh` | Applies system preferences. `./macos.sh --check` lists what differs without changing anything. |

Secrets and machine-only settings live in untracked files that the tracked ones include: `~/.zshenv.local`, `~/.gitconfig.local` and `~/.gitconfig.signing`.

## New Mac runbook

Create the account with the short name `gregwalsh`. `.zshrc` uses absolute paths under `/Users/gregwalsh`.

1. Sign in to iCloud and the App Store. The Brewfile installs App Store apps.
2. Copy the private files listed below from the old Mac.
3. Install the tools and clone over HTTPS with gh. The SSH key signs commits; it does not authenticate to GitHub.
   ```sh
   xcode-select --install          # wait for it to finish
   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
   eval "$(/opt/homebrew/bin/brew shellenv)"
   brew install gh
   gh auth login                   # GitHub.com, HTTPS, yes to "authenticate Git"
   gh repo clone walshg3/dots ~/git/dots
   ```
4. `cd ~/git/dots && ./bootstrap.sh`. Run it before you open Ghostty, AeroSpace and the others, so they don't write default configs first. If they already did, run `FORCE=1 ./link.sh`. Bootstrap does not install SbarLua or the `sketchybar-app-font-bg` font; follow the [SketchyBar Islands install steps](https://github.com/walshg3/sketchybar-islands#install) for those, then run `brew services restart sketchybar`.
5. `./macos.sh`, then log out and back in.
6. Open a new terminal and check that zsh starts without errors.
7. Work through "After bootstrap" below.

## Private files to copy by hand

These are left out of the repo on purpose. Move them by AirDrop or an encrypted disk, never a commit.

- `~/.ssh/` (keys, `config`, `allowed_signers`). Set `~/.ssh` to mode `700` and the private keys to `600`.
- `~/.gitconfig.signing`: sets `user.signingkey`. Commits fail until it is in place.
- `~/.zshenv.local`: tokens and machine-only env.
- `~/.config/secrets/`
- `~/.wakatime.cfg`
- Optional: `~/.histfile` (shell history).

## After bootstrap

- Grant Accessibility (and Screen Recording where asked) to AeroSpace, Hammerspoon, Raycast, sketchybar and borders. Grant Full Disk Access to sketchybar for the Messages unread badge.
- Raycast: export settings and data on the old Mac and import the file here.
- Copy or sync the Obsidian vault and `~/git/Agents-Wiki`. Neither is a git repo.
- Claude Code: copy `~/.claude.json`, plus `agents/`, `skills/`, `plugins/` and `projects/` from `~/.claude/`.
- Codex: start `codex` and run `/hooks` to trust the linked hooks. Trust lives in the untracked `~/.codex/config.toml`.
- Spicetify: once Spotify is installed, run `"$(brew --prefix spicetify-cli)/bin/spicetify" backup apply`. The Brewfile installs the CLI without linking it.
- Install `claude`, `t3`, `agy`, `fix-storage` and `hermes*` with their own installers. They live in `~/.local/bin` but are not in this repo.

## Maintenance

- Refresh the Brewfile with `brew bundle dump --force --file=~/.Brewfile`, then review the diff before committing. Check that the `trusted: true` markers and the third-party formulae at the bottom survived; bootstrap only trusts what is marked.
- Never commit tokens. `.gitignore` blocks the usual file names; check new config folders before you add them.
