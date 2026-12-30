# shellcheck shell=bash
# Read by interactive bash, by login bash through .bash_profile, and by some
# SSH commands. Must not print anything: output here breaks scp and rsync.

# shellcheck source=.config/.file/path.sh
. "${HOME}/.config/.file/path.sh"
# shellcheck source=.config/xdg/init.sh
. "${HOME}/.config/xdg/init.sh"

case $- in
    *i*) ;;
    *) return ;;
esac

# shellcheck source=.config/.file/init.sh
. "${HOME}/.config/.file/init.sh"

if command -v atuin >/dev/null; then
    eval "$(atuin init bash || true)"
fi
