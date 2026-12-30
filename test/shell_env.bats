#!/usr/bin/env bats
# Starts each shell from an empty environment and checks what it provides.
# Tests tagged "live" need the real toolchains under $HOME.

# Commands in single quotes are expanded by the shell under test.
# shellcheck disable=SC2016,SC2030,SC2031

bats_require_minimum_version 1.5.0

SYSTEM_PATH=/usr/bin:/bin:/usr/sbin:/sbin
USER="${USER:-$(id -un)}"

run_shell() {
  local shell="$1" flags="$2" command="$3"
  run --separate-stderr env -i HOME="${HOME}" USER="${USER}" TERM=xterm \
    PATH="${SYSTEM_PATH}" "${shell}" "${flags}" "${command}" </dev/null
}

# Usage: in_modes SHELL "FLAGS..." COMMAND CHECK
in_modes() {
  local flags
  for flags in $2; do
    run_shell "$1" "${flags}" "$3"
    [ "${status}" -eq 0 ] || { echo "$1 ${flags}: exit ${status}: ${stderr}"; return 1; }
    "$4" || { echo "$1 ${flags}: got '${output}'"; return 1; }
  done
}

in_every_zsh_mode() { in_modes zsh "-c -lc -ic -lic" "$@"; }

# `bash -c` reads no startup file, so it is tested on its own.
in_every_bash_mode() { in_modes bash "-lc -ic -lic" "$@"; }

# In macOS's bash 3.2, a failed [[ ]] in the middle of a test does not fail the
# test. A failed function call does, so tests use these functions instead.
output_has() { [[ "${output}" == *"$1"* ]] || { echo "no '$1' in '${output}'"; return 1; }; }
output_lacks() { [[ "${output}" != *"$1"* ]] || { echo "unexpected '$1' in '${output}'"; return 1; }; }
output_is_empty() { [ -z "${output}" ]; }
output_is_cargo_version() { [[ "${output}" == "cargo "* ]]; }
output_is_from_mise() { [[ "${output}" == "${HOME}/.local/share/mise/"* ]]; }
output_is_rustup_home() { [ "${output}" = "${HOME}/.local/share/rustup" ]; }

# bats test_tags=live
@test "cargo runs in every zsh mode" {
  in_every_zsh_mode 'cargo --version' output_is_cargo_version
}

# bats test_tags=live
@test "cargo runs in every bash mode" {
  in_every_bash_mode 'cargo --version' output_is_cargo_version
}

# bats test_tags=live
@test "cargo runs in bash -c with only the shims on PATH" {
  SYSTEM_PATH="${HOME}/.local/share/mise/shims:${SYSTEM_PATH}"
  run_shell bash -c 'cargo --version'
  output_is_cargo_version
  run_shell bash -c 'rustup show home'
  output_is_rustup_home
}

# bats test_tags=live
@test "rustup uses the configured home in every mode" {
  in_every_zsh_mode 'rustup show home' output_is_rustup_home
  in_every_bash_mode 'rustup show home' output_is_rustup_home
}

@test "zsh does not export the Hugging Face token" {
  in_every_zsh_mode 'printenv HF_TOKEN || true' output_is_empty
}

@test "a one-off EDITOR reaches tools started by mise" {
  run_shell zsh -c 'EDITOR=vim MISE_EXEC_AUTO_INSTALL=0 mise exec -- printenv EDITOR'
  [ "${output}" = vim ]
}

@test "mise tools win over Homebrew and system tools in every mode" {
  in_every_zsh_mode 'command -v rg' output_is_from_mise
  in_every_bash_mode 'command -v rg' output_is_from_mise
}

# Usage: path_from PATH. Prints the PATH that path.sh builds from it. Fails if
# path.sh stops a script that uses `set -e`.
path_from() {
  local shell
  for shell in "bash --norc" dash "zsh -f"; do
    # shellcheck disable=SC2086
    env -i HOME="${HOME}" PATH="$1" ${shell} -ec \
      '. "$HOME/.config/.file/path.sh"; echo "$PATH"' </dev/null ||
      { echo "${shell}: path.sh failed"; return 1; }
  done
}

# An empty entry means the current directory.
@test "empty PATH entries are dropped" {
  local path
  for path in ":${SYSTEM_PATH}" "${SYSTEM_PATH}:" "/usr/bin::/bin"; do
    run path_from "${path}"
    [ "${status}" -eq 0 ]
    output_has /usr/bin
    run grep -E '^:|::|:$' <<<"${output}"
    [ "${status}" -eq 1 ]
  done
}

@test "PATH is mise, ~/.local/bin, Homebrew, the system, then OrbStack, in every mode" {
  local order='printenv PATH | tr ":" "\n" | grep -xE "$HOME/.local/share/mise/shims|$HOME/.local/bin|/opt/homebrew/bin|/usr/local/bin|/usr/bin|$HOME/.orbstack/bin" | sed "s,^$HOME/,," | paste -sd " " -'
  output_is_in_order() {
    [ "${output}" = ".local/share/mise/shims .local/bin /opt/homebrew/bin /usr/local/bin /usr/bin .orbstack/bin" ]
  }
  in_every_zsh_mode "${order}" output_is_in_order
  in_every_bash_mode "${order}" output_is_in_order
}

@test "Homebrew's variables and completions are set in interactive shells" {
  run_shell zsh -c 'command -v brew'
  [ "${status}" -eq 0 ] || skip "Homebrew is not installed"
  output_is_prefix() { [ "${output}" = /opt/homebrew ]; }
  in_modes zsh "-ic -lic" 'printenv HOMEBREW_PREFIX' output_is_prefix
  in_modes bash "-ic -lic" 'printenv HOMEBREW_PREFIX' output_is_prefix
  run_shell zsh -ic 'echo "$FPATH"'
  output_has /opt/homebrew/share/zsh/site-functions
}

@test "Homebrew can read the Brewfile" {
  run_shell zsh -c 'command -v brew'
  [ "${status}" -eq 0 ] || skip "Homebrew is not installed"
  run_shell zsh -c 'brew bundle list --all --file="$HOME/.config/homebrew/Brewfile"'
  [ "${status}" -eq 0 ]
  output_has nmap
  output_has Pages
}

@test "a bash started from an interactive bash has no duplicate PATH entries" {
  run_shell bash -ic 'bash -ic "printenv PATH" </dev/null | tr ":" "\n" | sort | uniq -d'
  [ "${status}" -eq 0 ]
  output_is_empty
}

# CI installs every tool that the tests need, so a missing one is a failure there.
require_tool() {
  run_shell zsh -c "command -v $1"
  [ "${status}" -ne 0 ] || return 0
  [ "${CI:-}" != true ] || { echo "$1 is not installed"; return 1; }
  skip "$1 is not installed"
}

@test "starship draws the prompt in interactive bash and zsh" {
  require_tool starship
  run_shell bash -ic 'echo "$STARSHIP_SHELL"'
  [ "${output}" = bash ]
  run_shell zsh -ic 'echo "$STARSHIP_SHELL"'
  [ "${output}" = zsh ]
}

@test "atuin records history in interactive bash and zsh" {
  require_tool atuin
  run_shell bash -ic 'echo "${ATUIN_SESSION:+recording}"'
  [ "${output}" = recording ]
  run_shell zsh -ic 'echo "${ATUIN_SESSION:+recording}"'
  [ "${output}" = recording ]
}

@test "aliases and mise are set up in interactive bash and zsh" {
  run_shell bash -ic 'alias ll && echo "mise:$MISE_SHELL"'
  output_has mise:bash
  run_shell zsh -ic 'alias ll && echo "mise:$MISE_SHELL"'
  output_has mise:zsh
}

# Usage: visual_is VALUE [ASSIGNMENT]. Checks VISUAL in interactive bash and zsh
# started with that extra variable.
visual_is() {
  local shell
  for shell in bash zsh; do
    run_shell sh -c "$2 ${shell} -ic 'echo \"[\$VISUAL]\"'"
    [ "${output}" = "[$1]" ] || { echo "${shell}: got '${output}' '${stderr}'"; return 1; }
  done
}

@test "VISUAL is Zed where it is installed, except over SSH" {
  mkdir "${BATS_TEST_TMPDIR:?}/bin"
  printf '#!/bin/sh\n' >"${BATS_TEST_TMPDIR}/bin/zed"
  chmod +x "${BATS_TEST_TMPDIR}/bin/zed"
  SYSTEM_PATH="${BATS_TEST_TMPDIR}/bin:${SYSTEM_PATH}"
  visual_is "zed --wait"
  visual_is "" SSH_CONNECTION=test
  visual_is "nano" VISUAL=nano
}

@test "VISUAL is not set where Zed is not installed" {
  run_shell zsh -c 'command -v zed'
  [ "${status}" -ne 0 ] || skip "Zed is installed"
  visual_is ""
}

@test "ls writes no color codes into a pipe" {
  run_shell zsh -ic 'ls / | cat'
  output_has usr
  output_lacks $'\e['
  run_shell bash -ic 'ls / | cat'
  output_has usr
  output_lacks $'\e['
}

@test "PATH has no duplicates in any mode" {
  in_every_zsh_mode 'printenv PATH | tr ":" "\n" | sort | uniq -d' output_is_empty
  in_every_bash_mode 'printenv PATH | tr ":" "\n" | sort | uniq -d' output_is_empty
}

@test "zsh does not export its history settings" {
  in_every_zsh_mode 'printenv HISTFILE HISTSIZE SAVEHIST || true' output_is_empty
}

@test "interactive zsh keeps history in the XDG state directory" {
  run_shell zsh -ic 'echo "$HISTFILE $HISTSIZE $SAVEHIST"'
  [ "${output}" = "${HOME}/.local/state/zsh/.zsh_history 10000 10000" ]
}

@test "non-interactive login bash prints nothing at startup" {
  run_shell bash -lc ':'
  [ -z "${output}${stderr}" ]
}

@test "XDG_RUNTIME_DIR is a private directory in zsh and bash" {
  local command='find -H "$XDG_RUNTIME_DIR" -prune -type d -perm 700'
  run_shell zsh -c "${command}"
  [ -n "${output}" ]
  run_shell bash -lc "${command}"
  [ -n "${output}" ]
}

# Runs the script alone, without startup files. bash also reads .bashrc when
# its input is a network socket, so input comes from /dev/null.
source_xdg_only() {
  local variable="$1" value="$2" shell
  shift 2
  for shell in "bash --norc" "zsh -f"; do
    # shellcheck disable=SC2086
    run --separate-stderr env -i HOME="${HOME}" PATH="${SYSTEM_PATH}" "${variable}=${value}" \
      ${shell} -c '. "$HOME/.config/xdg/init.sh"; echo "[$(printenv '"${variable}"')]"' </dev/null
    "$@" || { echo "${shell}: got '${output}' '${stderr}'"; return 1; }
  done
}

was_rejected() { [ "${output}" = "[]" ] && [[ "${stderr}" == *"XDG_RUNTIME_DIR unset"* ]]; }

@test "XDG_RUNTIME_DIR is unset when others can read the directory" {
  chmod 755 "${BATS_TEST_TMPDIR}"
  source_xdg_only XDG_RUNTIME_DIR "${BATS_TEST_TMPDIR}" was_rejected
}

@test "every configuration file in the repository is linked into \$HOME" {
  cd "${BATS_TEST_DIRNAME:?}/.."
  local file files missing=
  files="$(git ls-files .apm .bash_profile .bashrc .claude .config .zshenv)"
  [ -n "${files}" ]
  while IFS= read -r file; do
    [ "${HOME}/${file}" -ef "${file}" ] || missing="${missing} ${file}"
  done <<<"${files}"
  [ -z "${missing}" ] || { echo "not linked:${missing}"; return 1; }
}

@test "folders with program data are not links into the repository" {
  local folder
  for folder in .apm .claude .config .config/atuin; do
    [ -d "${HOME}/${folder}" ]
    [ ! -L "${HOME}/${folder}" ]
  done
}
