# Configs

Portable, personal terminal configuration. Nothing employer- or machine-specific
belongs here: each config loads an optional, untracked local overlay for that.

| Config | Live path | Local overlay it loads |
| --- | --- | --- |
| `bashrc` | `~/.bashrc` | `~/.bash_aliases`, `~/.bashrc.local`, then `~/.bash_secrets` (interactive only) |
| `zshrc` | `~/.zshrc` | `~/.zsh_secrets`, `~/.zshrc.local` (before tmux auto-attach) |
| `zprofile` | `~/.zprofile` | `~/.zprofile.local` |
| `tmux/tmux.conf` | `~/.tmux.conf` | `~/.tmux.session.local.conf` (replaces the default windows of a new `main` session), `~/.tmux.local.conf` |
| `git/gitconfig`, `git/gitignore_global` | `~/.gitconfig`, `~/.gitignore_global` | `~/.gitconfig.local` (set `[user]` here; included last) |
| `vim/vimrc` | `~/.vimrc` | |
| `nvim/` | `~/.config/nvim` | `~/.config/nvim.local.lua` before plugins load; see [nvim/README.md](nvim/README.md) |
| `hammerspoon/init.lua` | `~/.hammerspoon/init.lua` | |
| `ghostty/config` | macOS: `~/Library/Application Support/com.mitchellh.ghostty/config`; else `~/.config/ghostty/config` | |
| `Brewfile` | | `brew bundle --file=configs/Brewfile` |

## Install

Use a stable, trusted checkout: changing branches or pulling affects live configs.
The installer reads `$SHELL` (override with `--shell bash` or `--shell zsh`),
links only that shell plus the common tools, and leaves the other shell alone.
Hammerspoon is macOS-only. Ghostty is linked on macOS or when on PATH.
Neovim and Linux Ghostty respect `XDG_CONFIG_HOME`.

```sh
bash tests/install.sh       # disposable HOME and clone
./install.sh --dry-run      # review every link before applying
./install.sh                # existing paths move to <path>.backup.<timestamp>
```

Before installing, preserve Git identity, editor and credential helpers in a
private `~/.gitconfig.local` (do not copy an existing include of itself).
Keep local tool paths and loaders in `~/.bashrc.local`. The installer leaves
login files alone: ensure the active Bash login profile sources `~/.bashrc`
once. For interactive CLI credentials only, create `~/.bash_secrets` outside
Git with mode 600, edit it privately, and use shell `export` statements.
Services should keep their own credentials. Exported values reach child processes.

Set `set -g @auto-main off` in `~/.tmux.local.conf` to disable the default
session. To customize Neovim locally, set `vim.g.harpoon_picker_key` or
`vim.opt.clipboard` in `nvim.local.lua` beside the `nvim` link.

Live edits affect the checkout. Review `git diff` before committing; never
put machine-specific data there. On a clean tracking branch, fetch and review
upstream, then use `git pull --ff-only`. Start a new shell, reopen Neovim or
run `tmux source-file ~/.tmux.conf` as needed. Rerun the installer for new
links. On macOS, Homebrew packages are separate: `brew bundle --file=configs/Brewfile`.

To undo an install, check each link with `readlink`, unlink only links still
pointing here, then move each corresponding timestamped backup back into place.
Leave private overlays intact. The installer also sets this clone's hooks path.

## Commit guard

`install.sh` sets `core.hooksPath=.githooks`, enabling `.githooks/pre-commit`. It
blocks commits containing token-shaped strings, credentials in URLs or assignments,
and hardcoded home-directory paths, plus any extra terms listed (one case-insensitive
regex per line) in the untracked `.git/info/denylist`, so this public repo never has
to name them. It prints only `file:line [rule]`. Check the whole tree with
`.githooks/pre-commit --all`; skip a reviewed false positive with `git commit --no-verify`.
