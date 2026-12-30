#!/bin/sh

alias brew_init="brew bundle install"

if [ -x /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv "${shell_name:?}" || true)"
fi
