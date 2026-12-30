#!/usr/bin/env bats
# Checks the git settings linked into $HOME, without the system's own settings.

setup() {
  export GIT_CONFIG_GLOBAL="${HOME}/.config/git/config" GIT_CONFIG_NOSYSTEM=1
  unset GIT_EDITOR
  git init -q "${BATS_TEST_TMPDIR:?}/repo"
  cd "${BATS_TEST_TMPDIR}/repo"
}

@test "Codeberg clones over HTTPS and pushes over SSH" {
  git remote add origin https://codeberg.org/owner/name.git
  run git remote get-url origin
  [ "${output}" = https://codeberg.org/owner/name.git ]
  run git remote get-url --push origin
  [ "${output}" = git@codeberg.org:owner/name.git ]
}

@test "the editor comes from VISUAL, then EDITOR" {
  run env VISUAL="zed --wait" EDITOR=hx TERM=xterm git var GIT_EDITOR
  [ "${output}" = "zed --wait" ]
  run env -u VISUAL EDITOR=hx TERM=xterm git var GIT_EDITOR
  [ "${output}" = hx ]
}

@test "GitHub logins come only from gh" {
  run git config --get-urlmatch credential.helper https://github.com
  [ "${output##*/}" = "gh auth git-credential" ]
}

@test "the config sets no login helper for other hosts" {
  [ -r "${GIT_CONFIG_GLOBAL}" ]
  run git config --get-all credential.helper
  [ -z "${output}" ]
}
