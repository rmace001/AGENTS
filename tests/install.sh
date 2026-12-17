#!/usr/bin/env bash
# Run in a disposable clone so install.sh cannot change this clone's hooks.
set -eu
repo=$(cd "$(dirname "$0")/.." && pwd)
base=$(mktemp -d "${TMPDIR:-/tmp}/dotfiles.XXXXXXXX")
trap 'rm -rf "$base"' EXIT
export HOME="$base/test home" SHELL=/bin/bash XDG_CONFIG_HOME="$base/xdg"
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE
mkdir -p "$HOME" "$base/repo" "$XDG_CONFIG_HOME/nvim"
cd "$base/repo"
git init -q
cp -R "$repo/install.sh" "$repo/configs" "$repo/.githooks" .
printf 'old shell\n' > "$HOME/.bashrc"
touch "$XDG_CONFIG_HOME/nvim/original"
./install.sh --dry-run > "$base/plan"
grep -Fq "link    $HOME/.bashrc ->" "$base/plan"
[[ ! -L $HOME/.bashrc && ! -e $HOME/.gitconfig ]]
if git config --local --get core.hooksPath; then exit 1; fi
for args in '--shell fish' '--shell' '--unknown'; do
  if ./install.sh $args 2> "$base/error"; then exit 1; fi
done
[[ ! -L $HOME/.bashrc ]]
./install.sh > "$base/log"
[[ -L $HOME/.bashrc && ! -e $HOME/.zshrc && ! -e $HOME/.bash_secrets ]]
[[ -L $XDG_CONFIG_HOME/nvim && -L $HOME/.tmux.conf && -L $HOME/.gitconfig ]]
[[ $(git config --local --get core.hooksPath) == .githooks ]]
if [[ $(uname) == Linux ]]; then [[ ! -e $HOME/.hammerspoon ]]; fi
bash --noprofile -ic 'alias ll' > "$base/aliases"
printf 'probe=local\n' > "$HOME/.bashrc.local"
(umask 077; printf 'probe=$probe:private\n' > "$HOME/.bash_secrets")
bash --noprofile -ic '[[ $probe == local:private ]]'
BASH_ENV="$HOME/.bashrc" bash --noprofile -c '[[ ! ${probe+x} ]]'
./install.sh --shell bash > "$base/repeat"
! grep -Eq '^(backup|link)' "$base/repeat" || exit 1
[[ -s $HOME/.bash_secrets ]]
unlink "$HOME/.bashrc"
mv "$HOME"/.bashrc.backup.* "$HOME/.bashrc"
unlink "$XDG_CONFIG_HOME/nvim"
mv "$XDG_CONFIG_HOME"/nvim.backup.* "$XDG_CONFIG_HOME/nvim"
[[ $(<"$HOME/.bashrc") == 'old shell' && -f $XDG_CONFIG_HOME/nvim/original ]]
./install.sh --shell zsh --dry-run > "$base/plan"
grep -Fq "link    $HOME/.zshrc ->" "$base/plan"
./install.sh --shell zsh > "$base/log"
[[ -L $HOME/.zshrc && -L $HOME/.zprofile && ! -L $HOME/.bashrc ]]
printf 'PASS: preview, arguments, shells, overlays, XDG, hooks, repeat install and rollback\n'
