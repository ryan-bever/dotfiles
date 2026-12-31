# 11/14/2024 - ulimit -a showing 256 file descriptors and lima/k is unable to start
ulimit -n 1048576
ulimit -u 6000

# 6/9/25 - NV Speed up - https://nvidia.slack.com/archives/C883BCR2R/p1749218751568489
ZSH_COMPDUMP="/tmp/.zcompdump-${USER}-$(hostname)-${ZSH_VERSION}"

# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:/usr/local/bin:$PATH
# Source in my other rc dotfiles that is shared with bash and zsh
if [ -f ~/.zshrc.pathrc ]; then
    source ~/.zshrc.pathrc
fi

# Prevent zsh from showing highlighted % on uncompleted output
# See: https://unix.stackexchange.com/questions/167582/why-zsh-ends-a-line-with-a-highlighted-percent-symbol
PROMPT_EOL_MARK=''


# User configuration
HISTFILE=~/.histfile
HISTSIZE=10000
SAVEHIST=10000
setopt APPEND_HISTORY 
setopt HIST_EXPIRE_DUPS_FIRST
setopt BANG_HIST
setopt EXTENDED_GLOB
setopt NOTIFY
unsetopt SHARE_HISTORY
unsetopt AUTO_CD 
unsetopt BEEP
bindkey -v
# Allows writing comments into a shell output instead of getting `zsh: bad pattern: #`
setopt INTERACTIVE_COMMENTS

#
# Command Completion Options
#
# This menu completion style requires a double tab press; instead of inserting the first selection automaticially.
# See: man zshoptions
zstyle ':completion:*' menu select
setopt AUTO_MENU
unsetopt MENU_COMPLETE

# Tell zsh not to trust it's command completion cache
# see: https://unix.stackexchange.com/questions/2179/rebuild-auto-complete-index-or-whatever-its-called-and-binaries-in-path-cach
zstyle ":completion:*:commands" rehash 1

# Add custom completions directory to fpath before compinit
fpath=(~/.zsh/completions $fpath)

# Load and initialize completion system early so compdef works in sourced files
autoload -Uz compinit
compinit -C


# 
# Load zap plugins
# See: https://github.com/zap-zsh/zap
#
# zap must be installed with:
# zsh <(curl -s https://raw.githubusercontent.com/zap-zsh/zap/master/install.zsh) --branch release-v1 --keep
[ -f "${XDG_DATA_HOME:-$HOME/.local/share}/zap/zap.zsh" ] && source "${XDG_DATA_HOME:-$HOME/.local/share}/zap/zap.zsh"
# plug "zsh-users/zsh-autosuggestions"
# plug "zap-zsh/zap-prompt"
plug "zsh-users/zsh-syntax-highlighting"
plug "fdellwing/zsh-bat"


# Preferred editor for local and remote sessions
export VISUAL='vim'
export EDITOR='vim'

# Source in aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"
#
if [ -f ~/.zshrc.aliasrc ]; then
    source ~/.zshrc.aliasrc
fi

# Source in my local .zshrc.secrets if it exits
# This file should not be checked into source control
if [ -f ~/.zshrc.secrets ]; then
    source ~/.zshrc.secrets
fi

# Source in my local .zshrc if it exits
if [ -f ~/.zshrc.local ]; then
    source ~/.zshrc.local
fi

# Source in completions
# Note this must be done after sourcing in .zshrc.local if .zshrc.local contains a eval "$(mise activate zsh)" as
# that is clobbering the completions.
if [ -f ~/.zshrc.completions ]; then
    source ~/.zshrc.completions
fi

# Set XDG_CONFIG_HOME for applications that support it
export XDG_CONFIG_HOME="$HOME/.config"

# Start starship prompt
eval "$(starship init zsh)"

# fzf (keep Ctrl-R for atuin; use fd + bat previews when available)
if command -v fzf >/dev/null 2>&1; then
  export FZF_CTRL_R_COMMAND=""
  export FZF_DEFAULT_OPTS="--height=45% --layout=reverse --border"
  if command -v fd >/dev/null 2>&1; then
    export FZF_DEFAULT_COMMAND='fd --type f --strip-cwd-prefix --hidden --follow --exclude .git'
    export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
    export FZF_ALT_C_COMMAND='fd --type d --strip-cwd-prefix --hidden --follow --exclude .git'
    _fzf_compgen_path() { fd --hidden --follow --exclude .git . "$1"; }
    _fzf_compgen_dir() { fd --type d --hidden --follow --exclude .git . "$1"; }
  fi
  if command -v bat >/dev/null 2>&1; then
    export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers --line-range=:200 {}'"
    export FZF_COMPLETION_PATH_OPTS="--preview 'if [ -d {} ]; then tree -C -L 2 {} | head -n 100; else bat --color=always --style=numbers --line-range=:200 {}; fi'"
  fi
  if command -v tree >/dev/null 2>&1; then
    export FZF_ALT_C_OPTS="--preview 'tree -C -L 2 {} | head -n 100'"
    export FZF_COMPLETION_DIR_OPTS="$FZF_ALT_C_OPTS"
  fi
  source <(fzf --zsh)
fi

if command -v zoxide >/dev/null 2>&1; then
  if command -v tree >/dev/null 2>&1; then
    export _ZO_FZF_OPTS="--no-sort --keep-right --nth=2.. --tabstop=1 --exit-0 --select-1 --height=45% --layout=reverse --border --preview 'tree -C -L 2 {2..} | head -n 100'"
  fi
  eval "$(zoxide init zsh)"
fi

[ -f "$HOME/.atuin/bin/env" ] && . "$HOME/.atuin/bin/env"
eval "$(atuin init zsh)"

eval "$(direnv hook zsh)"

# nv-launchpad: ensure ~/.local/bin on PATH
if [ -d "$HOME/.local/bin" ]; then
  case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) export PATH="$HOME/.local/bin:$PATH" ;;
  esac
fi
