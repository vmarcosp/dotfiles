#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
unset CODEX_HOME MISE_CONFIG_DIR XDG_CONFIG_HOME XDG_STATE_HOME
mkdir "$tmp/bin"
printf '%s\n' '#!/bin/sh' 'echo "$TEST_OS"' >"$tmp/bin/uname"
touch "$tmp/bin/omarchy"
chmod +x "$tmp/bin/"*
export PATH="$tmp/bin:$PATH"
. tests/scena-fixture.sh
for profile in macos pc; do (
  export HOME="$tmp/home $profile" TEST_OS=Linux
  mkdir -p "$HOME/repo/shared/agents" "$HOME/.config"
  cp -R install.sh cleanup.sh migrate.sh lib config games "$HOME/repo/"
  cd "$HOME/repo"
  prepare_scena_fixture "$tmp/scena-$profile"
  if [ "$profile" = macos ]; then
    export TEST_OS=Darwin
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
  view="$HOME/.local/share/dotfiles/agents/skills"
  mkdir -p "$view"
  ln -s "$PWD/config/shared/agents/skills/scena-self-host" "$view/scena-self-host"
  ./migrate.sh --dry-run >/dev/null
  [ ! -e "$HOME/.local/share/dotfiles/scena-skills" ]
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
  [ -e "$HOME/.agents/skills/forge/SKILL.md" ]
  [ ! -L "$HOME/.gitconfig" ]
  [ ! -L config/shared/agents/skills/scena-self-host ]
  ./migrate.sh >/dev/null
  ./install.sh --check >/dev/null
  if [ "$profile" = pc ]; then
    dir=config/omarchy/agents/skills/only-pc
    mkdir -p "$dir"
    touch "$dir/SKILL.md"
    ./install.sh --skills >/dev/null
    [ -f "$HOME/.agents/skills/only-pc/SKILL.md" ]
    rm "$dir/SKILL.md"
    ./install.sh --skills >/dev/null
    [ ! -L "$HOME/.agents/skills/only-pc" ]
    ./install.sh --check >/dev/null
  fi
  host=omarchy
  if [ "$profile" = macos ]; then host=macos; fi
  ln -s "$PWD/config/$host/bin/notification" "$HOME/bin/notification"
  ln -s "$PWD/$host/bin/notification" "$HOME/.local/bin/notification"
  ./cleanup.sh --links >/dev/null
  [ ! -L "$HOME/bin/notification" ]
  [ ! -L "$HOME/.local/bin/notification" ]
  ln -s /external/notification "$HOME/bin/notification"
  echo local > "$HOME/.local/bin/notification"
  ./cleanup.sh --links >/dev/null
  [ "$(readlink "$HOME/bin/notification")" = /external/notification ]
  [ "$(cat "$HOME/.local/bin/notification")" = local ]
  echo "Migration $profile OK"
); done
