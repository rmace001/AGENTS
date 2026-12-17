#!/usr/bin/env bash
# Exercise actual prompt expansion, not just the PS1 template.
set -eu
rc=$(cd "$(dirname "$0")/.." && pwd)/configs/bashrc
base=$(mktemp -d "${TMPDIR:-/tmp}/bash-prompt.XXXXXXXX")
trap 'rm -rf "$base"' EXIT
export GIT_CEILING_DIRECTORIES="$base" HOME="$base" TERM=tmux-256color HISTFILE= LC_ALL=C
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE PROMPT_COMMAND
cd "$HOME"
mkdir outside
cd outside
prompt() {
  local output
  output=$(printf '%s\nexit 0\n' "$1" | bash --noprofile --rcfile "$rc" -i 2>&1)
  # Readline can erase to end of line when the prompt gets shorter.
  output=${output//$'\e[K'/}
  if [[ $output != *"$2"* ]]; then
    printf 'Expected %q in %q\n' "$2" "$output" >&2
    exit 1
  fi
}
ok=$'\e[36m➜\e[0m  \e[1;35moutside\e[0m '
prompt true "${ok}exit"
TERM=dumb prompt true 'outside$ exit'
prompt false $'\e[31m➜\e[0m  \e[1;35moutside\e[0m exit'
git init -q -b main
branch=$'\e[32mgit:(\e[36mmain\e[32m)'
prompt true "$ok$branch"$'\e[0m exit'
touch example
prompt true "$branch"$' \e[33m✗\e[0m exit'
git add example
prompt true "$branch"$' \e[33m✗\e[0m exit'
git -c user.name=Test -c user.email=test@example.org commit -qm initial
prompt true "$branch"$'\e[0m exit'
git checkout -q --detach
sha=$(git rev-parse HEAD)
prompt true $'\e[36m'"${sha:0:7}"$'\e[32m)\e[0m exit'
# A ref is data, even when it looks like a shell expansion.
git checkout -qb 'topic/$(pwd)'
prompt true $'\e[36mtopic/$(pwd)\e[32m)\e[0m exit'
prompt 'cd ..' $'\e[1;35m~\e[0m exit'
printf 'PASS: arrow, directory, clean, untracked, staged, detached, literal refs, leaving repo\n'
