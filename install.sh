#!/usr/bin/env bash
# Symlink these configs into $HOME. Idempotent: correct links are left alone;
# an existing file or other link is moved to <path>.backup.<timestamp> first.
#   ./install.sh            link everything
#   ./install.sh --dry-run  show what would change
# Machine-specific additions go in untracked ~/.zshrc.local, ~/.zprofile.local,
# ~/.tmux.local.conf, ~/.tmux.session.local.conf and ~/.gitconfig.local.
set -euo pipefail

repo=$(cd "$(dirname "$0")" && pwd)
dry=0
[[ ${1:-} == --dry-run ]] && dry=1
stamp=$(date +%Y%m%d-%H%M%S)

if [[ $(uname) == Darwin ]]; then
  ghostty_config="$HOME/Library/Application Support/com.mitchellh.ghostty/config"
else
  ghostty_config="${XDG_CONFIG_HOME:-$HOME/.config}/ghostty/config"
fi

links=(
  configs/zshrc                 "$HOME/.zshrc"
  configs/zprofile              "$HOME/.zprofile"
  configs/tmux/tmux.conf        "$HOME/.tmux.conf"
  configs/git/gitconfig         "$HOME/.gitconfig"
  configs/git/gitignore_global  "$HOME/.gitignore_global"
  configs/vim/vimrc             "$HOME/.vimrc"
  configs/nvim                  "${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
  configs/hammerspoon/init.lua  "$HOME/.hammerspoon/init.lua"
  configs/ghostty/config        "$ghostty_config"
)

run() { if (( dry )); then echo "  would: $*"; else "$@"; fi; }

for ((i = 0; i < ${#links[@]}; i += 2)); do
  src=$repo/${links[i]} dst=${links[i+1]}
  if [[ -L $dst && $(readlink "$dst") == "$src" ]]; then
    echo "ok      $dst"
    continue
  fi
  run mkdir -p "$(dirname "$dst")"
  if [[ -e $dst || -L $dst ]]; then
    echo "backup  $dst -> $dst.backup.$stamp"
    run mv "$dst" "$dst.backup.$stamp"
  fi
  echo "link    $dst -> $src"
  run ln -s "$src" "$dst"
done

# Enable the tracked secret/denylist pre-commit check for this clone.
run git -C "$repo" config core.hooksPath .githooks
