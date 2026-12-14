HISTFILE=~/.zsh_history
HISTSIZE=1000
SAVEHIST=1000

bindkey -e

zstyle :compinstall filename '/home/casu/.zprofile'
autoload -Uz compinit
compinit
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'

# fzf shortcuts from Arch's fzf package: Ctrl+R searches command history,
# Ctrl+T picks files, Alt+C jumps into a folder, ** then Tab completes with fzf
[ -f /usr/share/fzf/key-bindings.zsh ] && source /usr/share/fzf/key-bindings.zsh
[ -f /usr/share/fzf/completion.zsh ] && source /usr/share/fzf/completion.zsh

fpath+=($HOME/.zsh/pure)
autoload -U promptinit; promptinit
prompt pure
zstyle ':prompt:pure:prompt:success' color green

alias ls="ls --color=auto"
alias tmux="tmux -2"
alias vim="nvim"
alias python="python3"

export FZF_DEFAULT_COMMAND='rg --files --hidden'
export FZF_DEFAULT_OPTS='--height 50%'

source ~/.zsh/zsh-autosuggestions/zsh-autosuggestions.zsh

# aliases
alias clear="clear && fet.sh"

# execute on startup
fet.sh
export PATH=/opt/cuda/bin:$PATH
