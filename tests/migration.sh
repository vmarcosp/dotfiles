#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
unset OMARCHY_MACHINE MISE_CONFIG_DIR XDG_CONFIG_HOME XDG_STATE_HOME
mkdir "$tmp/bin"
printf '%s\n' '#!/bin/sh' 'echo "$TEST_OS"' >"$tmp/bin/uname"
touch "$tmp/bin/omarchy"
chmod +x "$tmp/bin/"*
export PATH="$tmp/bin:$PATH"
for profile in macos pc macbook; do (
  export HOME="$tmp/home $profile" TEST_OS=Linux
  mkdir -p "$HOME/repo/shared/agents" "$HOME/.config"
  cp -R install.sh migrate.sh lib config games "$HOME/repo/"
  cd "$HOME/repo"
  if [ "$profile" = macos ]; then
    export TEST_OS=Darwin
  else
    mkdir -p "$HOME/.config/omarchy"
    echo "$profile" > "$HOME/.config/omarchy/machine"
  fi
  git init -q
  mkdir .koi
  echo draft > .koi/test
  git add .koi
  git -c user.name=test -c user.email=test@example.org commit -qm initial
  git rm -q .koi/test
  git -c user.name=test -c user.email=test@example.org commit -qm layout
  rm -f config/shared/agents/AGENTS.local.md
  echo local > shared/agents/AGENTS.local.md
  ln -s "$PWD/shared/agents" "$HOME/.agents"
  ln -s "$PWD/shared/nvim" "$HOME/.config/nvim"
  ln -s "$PWD/shared/zsh/.zshrc" "$HOME/.zshrc"
  echo original > "$HOME/.gitconfig"
  if ./migrate.sh >/dev/null 2>&1; then exit 1; fi
  [ "$(cat "$HOME/.gitconfig")" = original ]
  rm "$HOME/.gitconfig"
  ./migrate.sh --dry-run >/dev/null
  [ ! -e "$HOME/.local/state" ] && [ ! -e .koi/test ] || exit 1
  ./migrate.sh >/dev/null
  [ "$(cat .koi/test)" = draft ]
  [ "$(cat "$HOME/.agents/AGENTS.local.md")" = local ]
  ./install.sh --check >/dev/null
  ./migrate.sh | grep -q '^0 links, 0 local files'
  ./migrate.sh --rollback "$HOME"/.local/state/dotfiles/migrations/* >/dev/null
  [ "$(readlink "$HOME/.config/nvim")" = "$PWD/shared/nvim" ]
  [ -e "$HOME/.config/nvim/init.lua" ]
  [ -e "$HOME/.agents/AGENTS.md" ]
  [ -e "$HOME/.agents/skills/notification/SKILL.md" ]
  [ ! -L "$HOME/.gitconfig" ]
  ./migrate.sh >/dev/null
  ./install.sh --check >/dev/null
  echo "Migration $profile OK"
); done
