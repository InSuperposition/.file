#!/usr/bin/env bash
# Sets up a disposable CI machine the way the readme sets up a new one.
# Installs only the global tools that the tests use.
set -euo pipefail

if [ "${CI:-}" != true ]; then
  echo "prepare-runner.bash replaces startup files in \$HOME; it runs only in CI." >&2
  exit 1
fi

cd "$(dirname "${BASH_SOURCE[0]}")/.."
mise="${HOME}/.local/bin/mise"

# stow stops when a real file is already in the way.
aside="$(mktemp -d)"
for file in .bash_profile .bashrc .profile .zprofile .zshenv .zshrc; do
  if [ -e "${HOME}/${file}" ]; then
    mv "${HOME}/${file}" "${aside}/"
  fi
done

curl -fsSL https://mise.run | sh
"${mise}" trust mise.toml
"${mise}" bootstrap --yes --skip tools,task
"${mise}" install atuin ripgrep rust starship \
  actionlint aqua:google/keep-sorted bats betterleaks hk shellcheck
"${mise}" run bootstrap
