#!/usr/bin/env bash
# Link common configs and one shell, leaving login profiles for Bash alone.
set -euo pipefail
repo=$(cd "$(dirname "$0")" && pwd)
dry=0
shell=${SHELL:-}
shell=${shell##*/}
usage() { echo 'Usage: ./install.sh [--dry-run] [--shell bash|zsh]'; }
while (( $# )); do
  case $1 in
    --dry-run) dry=1 ;;
    --shell) [[ $# -ge 2 ]] || { usage >&2; exit 2; }; shell=$2; shift ;;
    --help|-h) usage; exit 0 ;;
    *) usage >&2; exit 2 ;;
  esac
  shift
done
case $shell in
  bash) links=(configs/bashrc "$HOME/.bashrc") ;;
  zsh) links=(configs/zshrc "$HOME/.zshrc" configs/zprofile "$HOME/.zprofile") ;;
  *) usage >&2; exit 2 ;;
esac

config=${XDG_CONFIG_HOME:-$HOME/.config}
[[ $HOME == /* && $HOME != / && $config == /* ]] || {
  echo 'Expected an absolute HOME (not /) and config directory' >&2; exit 2
}
links+=(
  configs/tmux/tmux.conf        "$HOME/.tmux.conf"
  configs/git/gitconfig         "$HOME/.gitconfig"
  configs/git/gitignore_global  "$HOME/.gitignore_global"
  configs/vim/vimrc             "$HOME/.vimrc"
  configs/nvim                  "$config/nvim"
)
if [[ $(uname) == Darwin ]]; then
  links+=(configs/hammerspoon/init.lua "$HOME/.hammerspoon/init.lua"
          configs/ghostty/config "$HOME/Library/Application Support/com.mitchellh.ghostty/config")
elif [[ -n $(type -P ghostty) ]]; then
  links+=(configs/ghostty/config "$config/ghostty/config")
fi

stamp=$(date +%Y%m%d-%H%M%S)
# Fail before moving anything if a source is missing or a backup would collide.
for ((i = 0; i < ${#links[@]}; i += 2)); do
  src=$repo/${links[i]} dst=${links[i+1]}
  [[ -e $src ]] || { echo "Missing: $src" >&2; exit 1; }
  if [[ -L $dst && $(readlink "$dst") == "$src" ]]; then continue; fi
  if [[ -e $dst.backup.$stamp || -L $dst.backup.$stamp ]]; then
    echo "Backup already exists for $dst; retry later" >&2; exit 1
  fi
done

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
