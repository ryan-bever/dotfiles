# Source in my other rc dotfiles that is shared with bash and zsh
if [ -f ~/.pathrc ]; then
    source ~/.pathrc
fi

if [ -f ~/.aliasrc ]; then
    source ~/.aliasrc
fi

# Source in my local .bashhrc if it exits
if [ -f ~/.bashrc.local ]; then
    source ~/.bashrc.local
fi



source /Users/rbever/.config/broot/launcher/bash/br

[[ -f ~/.bash-preexec.sh ]] && source ~/.bash-preexec.sh
eval "$(atuin init bash)"

# nv-launchpad: ensure ~/.local/bin on PATH
if [ -d "$HOME/.local/bin" ]; then
  case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) export PATH="$HOME/.local/bin:$PATH" ;;
  esac
fi
