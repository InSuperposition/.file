# `.file` repository

> a dotfile repository for macOS on Apple silicon, using [XDG Base Directory Specification](https://specifications.freedesktop.org/basedir-spec/basedir-spec-latest.html) to compartmentalize shell configuration. Uses the amazing [`mise`](https://mise.jdx.dev/) to link the files and install the tools, and [Homebrew](https://brew.sh/) to install the apps.

## Setup

### Shell configuration

Each setting has one home, chosen by the shell modes that need it.

| Shell mode | Example | zsh reads | bash reads |
| --- | --- | --- | --- |
| Non-interactive, non-login | script, `ssh host cmd` | `.zshenv` | nothing (`.bashrc` for some SSH commands) |
| Non-interactive, login | editor or agent running `-lc` | `.zshenv`, `.zprofile` | `.bash_profile` |
| Interactive, non-login | new pane or subshell | `.zshenv`, `.zshrc` | `.bashrc` |
| Interactive, login | new macOS terminal window | `.zshenv`, `.zprofile`, `.zshrc` | `.bash_profile` |

`.zprofile` and `.zshrc` are in `.config/zsh/`, because `.zshenv` sets `ZDOTDIR`.

| Kind of setting | Home |
| --- | --- |
| XDG variables | [`.config/xdg/init.sh`](.config/xdg/init.sh) |
| `PATH` order | [`.config/.file/path.sh`](.config/.file/path.sh) |
| Static tool variables, such as `CARGO_HOME` | `[env]` in [`.config/mise/config.toml`](.config/mise/config.toml) |
| Editor | `VISUAL` in [`.config/.file/init.sh`](.config/.file/init.sh): Zed, except over SSH. Otherwise `EDITOR` in the mise config |
| Interactive setup: prompt, completion, history, aliases | [`.zshrc`](.config/zsh/.zshrc), [`.bashrc`](.bashrc), [`.config/.file/init.sh`](.config/.file/init.sh) |

The extension names the shell that can load a file:

| Extension | Meaning |
| --- | --- |
| `.sh` | Plain POSIX `sh`. bash and zsh both load it |
| `.bash` | Needs bash |
| `.zsh` | Needs zsh |

mise applies `[env]` to the tools it starts and to interactive shells. To give
the same variables to another program in a script, run
`mise exec -- <command>`.

### SSH access to the Herdr host

Start Herdr manually in Mini-me's authenticated local Terminal, then attach
from Peterson. Claude and Git use the host's credentials inside Herdr panes.
The detailed guides are in `doc/`, which is kept out of Git.

### Set up a new machine

1. On GitHub click 'Use this template' or fork the repo. Keep it public until
   the setup is done, because the new machine has no GitHub login yet.
1. In your new repo, **change git user name and email** in [`.config/git/config`](.config/git/config).
1. Install [Homebrew](https://brew.sh/#install). It also installs Apple's
   developer tools, which include Git and a compiler.
1. Install [mise](https://mise.jdx.dev/installing-mise.html), then let it link
   the configuration, install the tools, and add the Git hook:

   ```sh
   curl -fsSL https://mise.run | sh
   ~/.local/bin/mise bootstrap --from https://github.com/<GITHUB_USER_NAME>/.file.git --from-dir ~/.file
   ~/.local/bin/mise trust ~/.file/mise.toml
   ```

   - If it stops because a real file such as `~/.bashrc` is in the way, add
     `--force-dotfiles`. mise moves the old file to
     `~/.local/state/mise/dotfiles-backups/`.
   - If a tool fails to install, run the same command again. The links are
     already in place, and finished parts are skipped.

1. Sign in to the App Store. The Brewfile installs apps from it.
1. Open a new terminal and install the Homebrew packages:

   ```sh
   brew bundle install --no-upgrade
   ```

Secrets are not covered: sign in to each service again, and restore keys from
your own backup.

`~/.bashrc`, `~/.bash_profile` and `~/.zshenv` are links into this repo. Some
installers add lines to them, so review `git status` before you commit.

## How It Works

### XDG Base Directory

[`.config/xdg/init.sh`](.config/xdg/init.sh) exports the XDG variables for bash
and zsh. Other scripts in [`.config/`](.config/) depend on them.

Some programs ignore XDG on macOS: Ollama, OrbStack, SSH and VS Code. Zed keeps
its settings in `~/.config/zed` but its data in `~/Library`. To list the files in
`$HOME` that do not follow XDG, run
[`xdg-ninja`](https://github.com/b3nj5m1n/xdg-ninja).

- [XDG Base Directory Summary and list of supported applications](https://wiki.archlinux.org/title/XDG_Base_Directory)
- [XDG Specification](https://specifications.freedesktop.org/basedir-spec/latest/)

### Homebrew

[`.config/homebrew/Brewfile`](.config/homebrew/Brewfile) lists the packages,
apps and VS Code extensions.

mise comes first: before you add a command-line tool here, look for it with
`mise registry <name>`. Use Homebrew only for apps, and for tools that mise does
not have. Two tools are exceptions: `coreutils`, because mise has a different
program under that name, and `git`.

```sh
# Install what is missing, without upgrades
brew bundle install --no-upgrade

# Show what is missing
brew bundle check --verbose --no-upgrade

# Add a package: install it, then record it
brew install nmap && brew bundle add nmap
brew install --cask orbstack && brew bundle add --cask orbstack

# Add an App Store app: find its id, then add `mas "Name", id: 123`
mas list
brew bundle edit

# Remove a package from the file, then uninstall it
brew bundle remove --cask orbstack && brew uninstall --cask orbstack

# Move a package from Homebrew to mise
mise use -g jq && brew uninstall jq && brew bundle remove jq
```

Do not run `brew bundle dump --force`. It replaces the file with everything on
this machine, including Rust tools that mise installs.

- [Homebrew Bundle](https://docs.brew.sh/Brew-Bundle-and-Brewfile)
- [Mac App Store CLI](https://github.com/mas-cli/mas)

### Links

mise links the files listed under `[dotfiles]` in [`mise.toml`](mise.toml) into
`$HOME`. Nothing else is linked. To link a new file or folder, add a line there,
then run these commands from the repo:

```sh
# Show what would change
mise dot apply --dry-run

# Create the links
mise dot apply

# Reload the zsh configuration
sz

# After removing a line: find links that no longer point to anything, then
# delete them
symlinks -rv ~/.config | grep dangling
symlinks -rd ~/.config
```

List single files, not the folder, when a program also keeps its own data or
logins there. `~/.claude` is an example. A linked folder would store that data in
this public repo.

- [mise dotfiles](https://mise.jdx.dev/dotfiles.html)

### mise

[`.config/mise/config.toml`](.config/mise/config.toml) lists the global tools and
the static environment variables. Projects add their own in a `mise.toml`.

```sh
mise install       # Install all tools
mise outdated      # Check for updates
mise self-update   # Update mise itself, including security fixes
```

- [Common mise commands](https://mise.jdx.dev/dev-tools/#common-commands)

## Checks

[`hk`](https://hk.jdx.dev/) runs the linters and shell tests listed in
[`hk.pkl`](hk.pkl) before each commit, and GitHub Actions runs them for each
pull request. To run them by hand:

```sh
mise run check
```

The shell tests check the configuration linked into `$HOME`, not other
checkouts of this repo.
