# zsh
export ZSH="$HOME/.oh-my-zsh"
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
export FZF_BASE=/opt/homebrew/opt/fzf
export BAT_THEME="Catppuccin-mocha"
#Enables history saving
HISTFILE=~/.histfile
HISTSIZE=10000
SAVEHIST=$HISTSIZE
setopt appendhistory
setopt share_history #share history between multiple instances of zsh
setopt HIST_IGNORE_ALL_DUPS

# Source environment
#if [ -f "$HOME"/.zshenv ]; then
#	source "$HOME"/.zshenv
#fi

# source grc
[[ -s "/etc/grc.zsh" ]] && source /etc/grc.zsh

# Source aliases
if [ -f "$HOME"/.aliases ]; then
  source ~/.aliases
fi



if type brew &>/dev/null; then
   FPATH=$(brew --prefix)/share/zsh-completions:$FPATH
fi
FPATH="$HOME/git/eza/completions/zsh:$FPATH"
fpath=(~/.grok/completions/zsh $fpath)
# Don't call compinit here: znap (below) stubs it and runs it once at the first
# prompt, so oh-my-zsh's call is a no-op too. Just add completion dirs to fpath.

##
#
# Znap plugin management
#
##
# Source zsh plugins
# Download Znap, if it's not there yet.
[[ -f ~/.config/zsnap/zsh-snap/znap.zsh ]] ||
    git clone --depth 1 -- \
        https://github.com/marlonrichert/zsh-snap.git ~/.config/zsnap/zsh-snap
# Start znap
source ~/.config/zsnap/zsh-snap/znap.zsh

# oh my zsh plugins
plugins=(
git sudo macos zoxide zsh-navigation-tools zsh-interactive-cd history-substring-search
wd universalarchive colored-man-pages zsh-ssh fzf-tab
zsh-autosuggestions )

fpath+=${ZSH_CUSTOM:-${ZSH:-~/.oh-my-zsh}/custom}/plugins/zsh-completions/src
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

source ~/.config/grc.zsh
export LS_COLORS="$(vivid generate catppuccin-mocha)"
#export LS_COLORS="$(vivid generate catppuccin-macchiato)"
#export LS_COLORS="$(vivid generate catppuccin-latte)"
# export LS_COLORS="$(vivid generate snazzy)"

#FZF
#export FZF_DEFAULT_COMMAND="fd . $HOME"
export FZF_DEFAULT_COMMAND="fd --type f --strip-cwd-prefix --hidden --follow --exclude '.git' --exclude '/Library/**' "
#export FZF_DEFAULT_COMMAND='rg --files --hidden 2> /dev/null'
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

# # Chroma Term
# alias ssh="ct ssh"

#spaceship
# source "/usr/local/opt/spaceship/spaceship.zsh"

#starship
eval "$(starship init zsh)"

# The Fuck
eval $(thefuck --alias)

# alias
alias nmap='grc nmap'
# alias cat='ccat'
# Agent shells (Claude Code, T3) need plain ls; keep eza for interactive use.
[ -z "$CLAUDECODE$T3CODE_THREAD_ID" ] && alias ls='eza -a --group-directories-first --icons=always'
#alias ls='eza --icons'
#alias ll='eza -l'
# sort by size
#alias lls='eza -lS'
# sort by date
#alias lld='eza -lD'
#alias la='eza -la'
#alias l='eza -l'
#alias lsd='eza -d */'
#alias lla='eza -la'
#alias lsltr='eza -snew --icons'
alias vi="nvim"
alias nt="terminal-notmux"

zstyle ':completion:*' menu no
zstyle ':completion:*:*:*:*:*' menu no
zstyle ':completion::complete:*' use-cache 1                    #enables completion caching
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
alias shopt='/Users/gregwalsh/git/Zshopt/shopt'
export VISUAL=vim
export EDITOR=vim

export PATH="/opt/homebrew/bin:$PATH"

# bun completions
[ -s "/Users/gregwalsh/.bun/_bun" ] && source "/Users/gregwalsh/.bun/_bun"



# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"
export PATH="$HOME/.local/bin:$PATH"

# >>> grok installer >>>
export PATH="$HOME/.grok/bin:$PATH"
# grok completions fpath moved to the top of the completion setup (see compinit note)
# <<< grok installer <<<
