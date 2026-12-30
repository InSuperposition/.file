#!/bin/sh

if command -v starship >/dev/null; then
    eval "$(starship init "${shell_name:?}" || true)"
fi
