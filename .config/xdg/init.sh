#!/bin/sh
# Exports the XDG base directories. Shared by bash and zsh.

_user_id="$(/usr/bin/id -u)"

# keep-sorted start
export XDG_CACHE_HOME="${HOME}/.cache"
export XDG_CONFIG_HOME="${HOME}/.config"
export XDG_DATA_HOME="${HOME}/.local/share"
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/tmp/${_user_id}-runtime}"
export XDG_STATE_HOME="${HOME}/.local/state"
# keep-sorted end

# True for an absolute path to a directory that this user owns with mode 0700.
# -H follows the path itself when it is a symlink.
is_private_directory() {
    case "$1" in
        /*) [ -n "$(/usr/bin/find -H "$1" -prune -type d -user "${_user_id}" -perm 700 2>/dev/null || true)" ] ;;
        *) return 1 ;;
    esac
}

# Create privately; -p tolerates another shell creating it first.
case "${XDG_RUNTIME_DIR}" in
    /*)
        if [ ! -e "${XDG_RUNTIME_DIR}" ] && [ ! -L "${XDG_RUNTIME_DIR}" ]; then
            (umask 077 && /bin/mkdir -p "${XDG_RUNTIME_DIR}") 2>/dev/null
        fi
        ;;
    *) ;;
esac

if ! is_private_directory "${XDG_RUNTIME_DIR}"; then
    unset XDG_RUNTIME_DIR
    printf '%s\n' 'xdg: XDG_RUNTIME_DIR unset; require an accessible absolute directory owned by this user with mode 0700.' >&2
fi

unset -f is_private_directory
unset _user_id
