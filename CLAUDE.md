# Instructions for this dotfiles repository

Shell and application settings for macOS on Apple silicon. mise links them into
`$HOME` and installs the tools, and Homebrew installs the apps. Read
[readme.md](readme.md) for setup, commands, and the files that each shell reads.

**Goal:** a command finds the same tool in every mode of zsh and bash.

**Not supported:** Linux and Intel Macs. Do not add code or settings for them.

**Constraint:** this checkout is linked into `$HOME`. Edits, branch switches and
stashes change running shells. Work in a separate `git worktree`, and never run
`mise bootstrap` or `mise dot apply` there: they would link `$HOME` to it.

## Where settings go

| Setting | Home |
| --- | --- |
| `PATH` order | `.config/.file/path.sh`, nowhere else |
| Static variables | `[env]` in `.config/mise/config.toml`, with mise's `xdg_*` variables for paths |
| Code that a tool must run in the shell | `.config/<tool>/init.sh`, loaded by `.config/.file/init.sh` |
| Aliases | `.config/.file/alias.sh` |
| Command-line tools | `.config/mise/config.toml`; Homebrew only when mise does not have the tool |
| Apps and other Homebrew packages | `.config/homebrew/Brewfile` |
| Links from `$HOME` to this repository | `[dotfiles]` in `mise.toml` |
| Tools and tasks for this repository | `mise.toml` |

## Rules

- Commit to a branch and open a pull request. Never commit to `main`.
- This repository is public. Never add a secret.
- Never link a folder where a program keeps its own data or logins, such as
  `~/.claude`. Link its files one by one.
- Name shell files for the shell that can load them: `.sh` is plain POSIX `sh`
  for bash and zsh, `.bash` needs bash, `.zsh` needs zsh.
- In an `init.sh`, use `$shell_name` (`bash` or `zsh`) when a tool has a version
  for each shell.
- Startup files must print nothing. Output breaks `scp` and `rsync`.
- In tests, use `[ ]` or a function, not `[[ ]]`. In macOS's bash 3.2, a failed
  `[[ ]]` in the middle of a test does not fail the test.
- Keep lists alphabetical between `keep-sorted` markers.
- Use lowercase `snake_case` file names for documents, such as `readme.md`.
- Update the readme when a command or the home of a setting changes.
- Run `mise run check` before you commit. Its shell tests check the settings
  linked into `$HOME`, not those in another worktree.
