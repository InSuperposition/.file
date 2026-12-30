# Read by every zsh: scripts, SSH commands, login shells and terminals.

ZDOTDIR="$HOME/.config/zsh"
typeset +x ZDOTDIR

# /etc/zshrc checks this before .zshrc runs: keep one shared history file.
export SHELL_SESSION_HISTORY=0

typeset -U path PATH
source "$HOME/.config/.file/path.sh"
source "$HOME/.config/xdg/init.sh"
