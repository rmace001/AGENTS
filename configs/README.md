# Configs

Portable, personal terminal configuration. Nothing employer- or machine-specific
belongs here: each config loads an optional, untracked local overlay for that.

| Config | Live path | Local overlay it loads |
| --- | --- | --- |
| `zshrc` | `~/.zshrc` | `~/.zshrc.local` (before tmux auto-attach) |
| `zprofile` | `~/.zprofile` | `~/.zprofile.local` |
| `tmux/tmux.conf` | `~/.tmux.conf` | `~/.tmux.session.local.conf` (replaces the default windows of a new `main` session), `~/.tmux.local.conf` |
| `git/gitconfig`, `git/gitignore_global` | `~/.gitconfig`, `~/.gitignore_global` | `~/.gitconfig.local` (set `[user]` here; included last) |
| `vim/vimrc` | `~/.vimrc` | |
| `nvim/` | `~/.config/nvim` | see [nvim/README.md](nvim/README.md) |
| `hammerspoon/init.lua` | `~/.hammerspoon/init.lua` | |
| `ghostty/config` | macOS: `~/Library/Application Support/com.mitchellh.ghostty/config`; else `~/.config/ghostty/config` | |
| `Brewfile` | | `brew bundle --file=configs/Brewfile` |

## Install

```sh
./install.sh --dry-run   # preview
./install.sh             # symlink everything; existing files move to <path>.backup.<timestamp>
brew bundle --file=configs/Brewfile
```

The links point into this clone, so editing a live config edits the repo; review
`git diff` and commit. Installers that append to `~/.zshrc` therefore show up as
changes here: move anything machine-specific into `~/.zshrc.local` instead.

## Commit guard

`install.sh` sets `core.hooksPath=.githooks`, enabling `.githooks/pre-commit`. It
blocks commits containing token-shaped strings, credentials in URLs or assignments,
and hardcoded home-directory paths, plus any extra terms listed (one case-insensitive
regex per line) in the untracked `.git/info/denylist`, so this public repo never has
to name them. It prints only `file:line [rule]`. Check the whole tree with
`.githooks/pre-commit --all`; skip a reviewed false positive with `git commit --no-verify`.
