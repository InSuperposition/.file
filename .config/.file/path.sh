#!/bin/sh
# The only place that orders PATH: mise, then ~/.local/bin, then Homebrew, then
# the system, then OrbStack. Shared by bash and zsh. Safe to source repeatedly.

# Keep the first of any repeated PATH entries. Drop empty ones, because they mean
# the current directory.
deduplicate_path() {
    _rest="${PATH}:"
    _unique=
    while [ -n "${_rest}" ]; do
        _entry="${_rest%%:*}"
        _rest="${_rest#*:}"
        [ -n "${_entry}" ] || continue
        case "${_unique}:" in
            *":${_entry}:"*) ;;
            *) _unique="${_unique}:${_entry}" ;;
        esac
    done
    PATH="${_unique#:}"
    unset _rest _unique _entry
}

# Earlier directories win. Directories that do not exist are harmless.
PATH="${HOME}/.local/share/mise/shims:${HOME}/.local/bin:/opt/homebrew/bin:/opt/homebrew/sbin:/usr/local/bin:${PATH}:${HOME}/.orbstack/bin"
deduplicate_path
export PATH

unset -f deduplicate_path
