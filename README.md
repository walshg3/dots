# dots

Personal dotfiles for this Mac. Private.

## Layout

`home/` mirrors `$HOME`. `./link.sh` symlinks each item into place and is safe to re-run. It skips anything that already exists as a real file or folder.

Tracked: `.zshrc`, `.zshenv`, `.aliases`, `.gitconfig`, `.gitconfig.functions`, `.gitignore_global`, `.Brewfile`, `.hammerspoon/`, `.config/kitty/`, `.config/cava/config`, `.local/bin/helper`.

## Not tracked on purpose

- `~/.gitconfig.local` and `~/.gitconfig.signing`: machine identity and signing, included by `.gitconfig`.
- `~/.config/spicetify`: managed by spicetify itself.
- `~/.config/dynamic-island-sketchybar`: a copy of https://github.com/crissNb/Dynamic-Island-Sketchybar at commit 3f44ac6.
- Anything holding tokens. `.gitignore` blocks the usual file names; check before adding new config folders.

## History

Started 2026-11 from the live files of an older setup that was symlinked into a clone of someone else's dotfiles repo.
