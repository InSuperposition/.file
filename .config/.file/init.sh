#!/bin/sh
# Read by interactive bash and zsh. Sets up tools that need code to run in the
# shell. The files below use shell_name to load the version for this shell.
# shellcheck disable=SC1091,SC2034 # Each file is checked by itself.

if [ -n "${ZSH_VERSION:-}" ]; then
    shell_name=zsh
else
    shell_name=bash
fi

. "${XDG_CONFIG_HOME:?}"/homebrew/init.sh
# Homebrew puts itself first on PATH, so restore the order.
. "${XDG_CONFIG_HOME}"/.file/path.sh
# Adds the tools for the current directory in front of PATH.
. "${XDG_CONFIG_HOME}"/mise/init.sh
. "${XDG_CONFIG_HOME}"/starship/init.sh

# Tools that open an editor use VISUAL first, then EDITOR from the mise config.
# Over SSH, a window would open on the wrong machine.
if [ -z "${VISUAL:-}${SSH_CONNECTION:-}" ] && command -v zed >/dev/null; then
    export VISUAL="zed --wait"
fi

# Load user-specific aliases
. "${XDG_CONFIG_HOME}"/.file/alias.sh

unset shell_name
