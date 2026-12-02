# zsh interactive config. Environment and PATH basics live in .zshenv.

# History
HISTFILE=~/.histfile
HISTSIZE=10000
SAVEHIST=$HISTSIZE
setopt appendhistory
setopt share_history # share history between running shells
setopt HIST_IGNORE_ALL_DUPS

# Aliases
[ -f ~/.aliases ] && source ~/.aliases

# Completion paths. Don't call compinit here: znap (below) stubs it and runs it
# once at the first prompt, so oh-my-zsh's call is a no-op too.
if type brew &>/dev/null; then
  FPATH=$(brew --prefix)/share/zsh-completions:$FPATH
fi
fpath=(~/.grok/completions/zsh $fpath)

# Znap (downloads itself on first run)
[[ -f ~/.config/zsnap/zsh-snap/znap.zsh ]] ||
  git clone --depth 1 -- \
    https://github.com/marlonrichert/zsh-snap.git ~/.config/zsnap/zsh-snap
source ~/.config/zsnap/zsh-snap/znap.zsh

# oh-my-zsh
export ZSH="$HOME/.oh-my-zsh"
export FZF_BASE=/opt/homebrew/opt/fzf
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
plugins=(
  git sudo macos zoxide zsh-navigation-tools zsh-interactive-cd history-substring-search
  wd universalarchive colored-man-pages zsh-ssh fzf-tab
  zsh-autosuggestions
)
source $ZSH/oh-my-zsh.sh

# zsh-syntax-highlighting must be sourced AFTER oh-my-zsh, and the Catppuccin
# theme must be sourced AFTER zsh-syntax-highlighting to override default styles.
source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
source ~/.zsh/catppuccin_mocha-zsh-syntax-highlighting.zsh
bindkey '^[[A' history-substring-search-up
bindkey '^[[B' history-substring-search-down

# Auto-start tmux for top-level interactive terminals only. The extra guards stop
# programmatic/agent shells (Claude Code, Claude Desktop, other AI agents) and
# non-tty shells from spawning orphan auto-numbered sessions that never get reaped.
# Each real terminal still gets its own independent session (no shared-client
# clobbering). Set NO_TMUX=1 to opt out for a given shell.
export NO_TMUX=1  # Temporary: disable automatic tmux startup for Herdr testing.
if [[ -o interactive && -z "$TMUX" && -z "${NO_TMUX:-}" \
      && -z "$CLAUDECODE" && -z "$AI_AGENT" \
      && "$(ps -p "$PPID" -o comm= 2>/dev/null)" != */Claude \
      && -t 1 ]]; then
  command -v tmux >/dev/null 2>&1 && tmux
fi

# Colors
source ~/.config/grc.zsh
export LS_COLORS="$(vivid generate catppuccin-mocha)"
export BAT_THEME="Catppuccin-mocha"

# fzf
export FZF_DEFAULT_COMMAND="fd --type f --strip-cwd-prefix --hidden --follow --exclude '.git' --exclude '/Library/**' "
export FZF_DEFAULT_OPTS="
--layout=reverse
--info=inline
--height=80%
--multi
--color=fg:#cad3f5,header:#ed8796,info:#c6a0f6,pointer:#f4dbd6 \
--color=marker:#f4dbd6,fg+:#cad3f5,prompt:#c6a0f6,hl+:#ed8796 \
--color=bg+:#363a4f,bg:#24273a,spinner:#f4dbd6,hl:#ed8796
--preview-window=:hidden
--preview '([[ -f {} ]] && (bat --style=numbers --color=always {} || cat {})) || ([[ -d {} ]] && (tree -C {} | less)) || echo {} 2> /dev/null | head -200'
--prompt='∼ ' --pointer='▶' --marker='✓'
--bind '?:toggle-preview'
--bind 'ctrl-a:select-all'
--bind 'ctrl-y:execute-silent(echo {+} | pbcopy)'
--bind 'ctrl-e:execute(echo {+} | xargs -o vim)'
--bind 'ctrl-v:execute(code {+})'
"
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND="fd -t d . $HOME"
source /opt/homebrew/opt/fzf/shell/key-bindings.zsh

# Completion menu (fzf-tab)
zstyle ':completion:*' menu no
zstyle ':completion:*:*:*:*:*' menu no
zstyle ':completion::complete:*' use-cache 1
zstyle ':completion::complete:*' cache-path ~/.zsh/cache
zstyle ':fzf-tab:*' fzf-flags \
  --height=80% \
  --layout=reverse \
  --info=inline \
  --color=bg:#1e1e2e,bg+:#313244,fg:#cdd6f4,fg+:#cdd6f4 \
  --color=hl:#f38ba8,hl+:#f38ba8,header:#f5c2e7,info:#cba6f7 \
  --color=marker:#f5e0dc,prompt:#cba6f7,pointer:#f5e0dc,spinner:#f5e0dc \
  --color=border:#6c7086,gutter:#1e1e2e
zstyle ':fzf-tab:*' group-colors \
  $'\033[38;2;137;180;250m' \
  $'\033[38;2;203;166;247m' \
  $'\033[38;2;166;227;161m' \
  $'\033[38;2;249;226;175m' \
  $'\033[38;2;245;194;231m' \
  $'\033[38;2;148;226;213m'

# Prompt and tools
eval "$(starship init zsh)"
eval $(thefuck --alias)

# Aliases that depend on the tools above
alias nmap='grc nmap'
# Agent shells (Claude Code, T3) need plain ls; keep eza for interactive use.
[ -z "$CLAUDECODE$T3CODE_THREAD_ID" ] && alias ls='eza -a --group-directories-first --icons=always'
alias vi="nvim"
alias nt="terminal-notmux"
[ -x "$HOME/git/Zshopt/shopt" ] && alias shopt="$HOME/git/Zshopt/shopt"

# bun
export BUN_INSTALL="$HOME/.bun"
[ -s "$BUN_INSTALL/_bun" ] && source "$BUN_INSTALL/_bun"

# PATH additions that must come before Homebrew
export PATH="$BUN_INSTALL/bin:$PATH"
export PATH="$HOME/.local/bin:$PATH"
# >>> grok installer >>>
export PATH="$HOME/.grok/bin:$PATH"
# <<< grok installer <<<


# Added by Antigravity CLI installer
export PATH="/Users/gregwalsh/.local/bin:$PATH"

# Show Fastfetch once per terminal, before the first prompt.
if [[ -t 0 && -t 1 && -z "${ZSH_EXECUTION_STRING:-}" && -n "$TTY" \
      && "$TTY" != "${DOTS_FASTFETCH_TTY:-}" && -x /opt/homebrew/bin/fastfetch ]]; then
  export DOTS_FASTFETCH_TTY="$TTY"
  fastfetch
fi
