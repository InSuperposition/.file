# Read by interactive zsh. Options: https://zsh.sourceforge.io/Doc/Release/Options.html

source "$HOME/.config/.file/init.sh"

# Replace the values from /etc/zshrc. Not exported, so that a bash started from
# this shell does not write to the zsh history file.
typeset +x HISTFILE HISTSIZE SAVEHIST
HISTFILE="$XDG_STATE_HOME/zsh/.zsh_history"
HISTSIZE=10000
SAVEHIST=10000

# Ensure the history parent directory exists before zsh tries to write HISTFILE.
[[ ! -d "$XDG_STATE_HOME/zsh" ]] && mkdir -p "$XDG_STATE_HOME/zsh"

setopt INC_APPEND_HISTORY
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_FIND_NO_DUPS
setopt HIST_SAVE_NO_DUPS

[[ ! -d "$XDG_DATA_HOME/zsh/completions" ]] && mkdir -p "$XDG_DATA_HOME/zsh/completions"
[[ ! -d "$XDG_CACHE_HOME/zsh" ]] && mkdir -p "$XDG_CACHE_HOME/zsh"

typeset -U fpath  # Remove duplicates paths for loading completions
# Personal completions first, OrbStack's last
fpath=("$XDG_DATA_HOME/zsh/completions" $fpath "$HOME/.orbstack/shell/completions/zsh")

# Load completions. compinit ignores its cache when the completion files change,
# and warns about completion files that other users can edit.
autoload -Uz compinit
compinit -d "$XDG_CACHE_HOME/zsh/zcompdump"

if command -v zsh-patina >/dev/null; then
    eval "$(zsh-patina activate)"
fi

ZSHRC_PATH="$XDG_CONFIG_HOME/zsh/.zshrc"

alias ez="${VISUAL:-${EDITOR:-hx}} $ZSHRC_PATH"
alias sz="source $ZSHRC_PATH"

if command -v atuin >/dev/null; then
    eval "$(atuin init zsh)"
fi
