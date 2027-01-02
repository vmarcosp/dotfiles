#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
for file in install.sh cleanup.sh migrate.sh lib/*.sh config/*/*.sh; do bash -n "$file"; done
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/repo"
cp -R install.sh lib config games "$tmp/repo/"
cd "$tmp/repo"
rm -f config/shared/agents/AGENTS.local.md
printf '%s\n' '#!/bin/sh' 'echo "$TEST_OS"' >"$tmp/bin/uname"
printf '%s\n' '#!/bin/sh' 'exit 99' >"$tmp/bin/omarchy"
chmod +x "$tmp/bin/"*

export PATH="$tmp/bin:$PATH"
unset OPENCODE_CONFIG CLAUDE_CONFIG_DIR CODEX_HOME MISE_CONFIG_DIR MISE_GLOBAL_CONFIG_FILE XDG_CONFIG_HOME
./install.sh --help | grep -q -- '--check-mcp'
if ./install.sh --bad-option >/dev/null 2>&1; then exit 1; fi
if ./install.sh --links --check >/dev/null 2>&1; then exit 1; fi
for profile in macos pc; do
  export HOME="$tmp/home $profile"
  mkdir -p "$HOME/.config/nvim" "$HOME/bin"
  echo original > "$HOME/.config/nvim/init.lua"
  ln -s missing "$HOME/bin/pnpx"
  export TEST_OS=Linux
  if [ "$profile" = macos ]; then export TEST_OS=Darwin; fi
  run() { ./install.sh "$@" </dev/null >/dev/null; }
  ln -s "$PWD/shared/bin/pr-artifact" "$HOME/bin/pr-artifact"
  private="$HOME/.local/share/dotfiles/private-skills"
  mkdir -p "$private/my-private"
  touch "$private/my-private/SKILL.md"
  run --dry-run
  [ -L "$HOME/bin/pr-artifact" ]
  [ ! -e "$HOME/.agents" ] && [ ! -e "$HOME/.config/omarchy" ] || exit 1
  if ./install.sh --check >"$tmp/check" 2>&1; then exit 1; fi
  grep -Fq "$HOME/.codex/config.toml" "$tmp/check"
  grep -Fq "$HOME/.config/nvim" "$tmp/check"
  grep -Fq "$HOME/.local/share/dotfiles/agents/AGENTS.md" "$tmp/check"
  [ ! -e "$HOME/.codex" ]
  run --links
  codex="$HOME/.codex/config.toml"
  [ -f "$codex" ] && [ ! -L "$codex" ] || exit 1
  cmp config/shared/codex/defaults.toml "$codex"
  if grep -Eq '^\[(projects|hooks\.)|trusted_hash|trust_level' "$codex"; then exit 1; fi
  python3 -c 'import os, sys; assert os.stat(sys.argv[1]).st_mode & 0o777 == 0o600' "$codex"
  echo '# local preferences' >> "$codex"
  run --links
  grep -qx '# local preferences' "$codex"
  [ -L "$HOME/bin/pr-artifact" ]
  [ -L "$HOME/bin/worktree" ]
  instructions="$HOME/.agents/AGENTS.md"
  for dst in "$HOME/AGENTS.md" "$HOME/.claude/CLAUDE.md" "$HOME/.codex/AGENTS.md" "$HOME/.config/opencode/AGENTS.md"; do
    [ "$instructions" -ef "$dst" ]
  done
  [ ! -e "$HOME/.agents/AGENTS.local.md" ]
  [ "$HOME/.claude/commands" -ef config/shared/agents/commands ]
  mkdir -p "$HOME/.codex/skills" "$HOME/.config/opencode/commands"
  ln -s "$PWD/config/shared/codex/skills/obsolete" "$HOME/.codex/skills/obsolete"
  ln -s "$PWD/config/shared/agents/commands/obsolete.md" "$HOME/.config/opencode/commands/obsolete.md"
  ln -s missing "$HOME/.codex/skills/external"
  run --skills
  [ ! -L "$HOME/.codex/skills/obsolete" ]
  [ ! -L "$HOME/.config/opencode/commands/obsolete.md" ]
  [ -L "$HOME/.codex/skills/external" ]
  [ -d "$HOME/.claude/agents" ]
  [ ! -L "$HOME/.claude/rules" ]
  [ -f "$HOME/.agents/rules/context7.md" ]
  if grep -q resolve-library-id "$instructions"; then exit 1; fi
  if [ "$profile" = macos ]; then
    grep -q VTEX "$instructions"
    if grep -q omarchy- "$instructions"; then exit 1; fi
  else
    grep -q "omarchy-$profile" "$instructions"
    if grep -q VTEX "$instructions"; then exit 1; fi
  fi
  skills="$HOME/.agents/skills"
  [ "$skills" -ef "$HOME/.claude/skills" ]
  [ "$skills/my-private" -ef "$private/my-private" ]
  [ -f "$skills/skill-manager/SKILL.md" ]
  [ "$HOME/.agents/rules/lead.md" -ef config/shared/agents/rules/lead.md ]
  for name in qa research review forge demo; do
    [ "$skills/$name/SKILL.md" -ef "config/shared/agents/skills/$name/SKILL.md" ]
  done
  [ "$skills/explain" -ef config/shared/agents/skills/explain ]
  [ -x "$skills/explain/scripts/new" ]
  [ -x "$skills/explain/scripts/render" ]
  project=$("$skills/explain/scripts/new" forge)
  [[ $project == "$HOME/Videos/explain/forge/"* ]]
  [ -f "$project/scene.js" ]
  [ -f "$project/fonts/dm-sans.woff2" ]
  [ "$project" != "$("$skills/explain/scripts/new" forge)" ]
  if "$skills/explain/scripts/new" ../escape 2>/dev/null; then exit 1; fi
  for name in notification richview nous; do [ ! -L "$skills/$name" ]; done
  if [ "$profile" = macos ]; then
    [ "$skills/handoff" -ef config/macos/agents/skills/handoff ]
    for name in brain orchestrate feature-flow; do [ -e "$skills/$name/SKILL.md" ]; done
  else
    [ "$skills/handoff" -ef config/omarchy/agents/skills/handoff ]
    for name in brain orchestrate feature-flow; do [ ! -L "$skills/$name" ]; done
  fi
  mv "$private/my-private" "$private/forge"
  if run --skills 2>/dev/null; then exit 1; fi
  [ -L "$skills/my-private" ]
  mv "$private/forge" "$HOME/saved"
  if run --check; then exit 1; fi
  run --skills
  [ ! -L "$skills/my-private" ]
  [ -f "$HOME/saved/SKILL.md" ]
  [ ! -e "$HOME/.cursor" ]
  [ ! -e "$HOME/.gemini" ]
  ./install.sh --check </dev/null >/dev/null
  ./install.sh --links </dev/null >/dev/null
  [ "$(cat "$HOME"/.config/nvim.bak.dotfiles.*/nvim/init.lua)" = original ]
  [ "$(readlink "$HOME"/bin/pnpx.bak.dotfiles.*/pnpx)" = missing ]
  [ "$(readlink "$HOME/.config/nvim")" = "$PWD/config/shared/nvim" ]
  [ "$(find "$HOME" -name '*.bak.dotfiles.*' | wc -l)" -eq 2 ]
  if [ "$profile" = macos ]; then
    [ ! -L "$HOME/Library/Application Support/com.mitchellh.ghostty/config" ]
    [ ! -L "$HOME/.config/mise/conf.d/omarchy.toml" ]
    [ ! -L "$HOME/bin/awake" ]
    [ ! -e "$HOME/.config/hypr" ]
  else
    [ ! -L "$HOME/.config/ghostty/config" ]
    [ -L "$HOME/.config/mise/conf.d/omarchy.toml" ]
    [ ! -e "$HOME/.config/omarchy/machine" ]
  fi
  [ "$(readlink "$HOME/.config/mise/conf.d/dotfiles.toml")" = "$PWD/config/shared/mise/dotfiles.toml" ]
  if command -v mise >/dev/null; then
    (
      cd "$HOME"
      export MISE_OFFLINE=1 MISE_LOG_LEVEL=error MISE_CONFIG_DIR="$HOME/.config/mise"
      export MISE_DATA_DIR="$HOME/data/mise" MISE_CACHE_DIR="$HOME/cache/mise"
      [ "$(mise current node)" = 26 ]
      printf '[tools]\nnode = "24.1.0"\n' > "$MISE_CONFIG_DIR/config.toml"
      [ "$(mise current node)" = 24.1.0 ]
    )
  fi
  if [ "$profile" != macos ]; then
    . config/omarchy/packages.sh
    case "$profile:${OMARCHY_PACKAGES[*]}" in
      pc:*obs-studio*|pc:*retroarch*|pc:*tmux*) exit 1 ;;
      pc:*spotify*) ;;
      *) exit 1 ;;
    esac
  fi
  [ ! -L "$HOME/bin/notification" ]
  [ ! -L "$HOME/.local/bin/notification" ]
  ln -s "$PWD/config/shared/agents/rules" "$HOME/.claude/rules"
  echo private > config/shared/agents/AGENTS.local.md
  ln -s "$PWD/config/shared/agents/AGENTS.local.md" "$HOME/.agents/AGENTS.local.md"
  run --dry-run
  [ -L "$HOME/.agents/AGENTS.local.md" ]
  run --skills
  [ ! -L "$HOME/.claude/rules" ]
  [ ! -L "$HOME/.agents/AGENTS.local.md" ]
  [ ! -e config/shared/agents/AGENTS.local.md ]
  grep -qx private "$instructions"
  echo conflict > config/shared/agents/AGENTS.local.md
  if run --skills 2>/dev/null; then exit 1; fi
  grep -qx conflict config/shared/agents/AGENTS.local.md
  grep -qx private "$HOME/.agents/AGENTS.local.md"
  rm config/shared/agents/AGENTS.local.md
  echo updated > "$HOME/.agents/AGENTS.local.md"
  if run --check; then exit 1; fi
  run --skills
  grep -qx updated "$instructions"
  run --check
  ./install.sh --check-secrets >/dev/null
  ./install.sh --secrets </dev/null >/dev/null
  ./install.sh --mcp >/dev/null
  ./install.sh --check-mcp >/dev/null
  echo "$profile OK"
done
mkdir -p "$HOME/.cursor" "$HOME/.gemini/config"
echo keep > "$HOME/.cursor/mcp.json"
echo '{"mcp":{"playwright":{"type":"local","command":["npx","-y","@playwright/mcp@latest"],"enabled":true},"context7":{"type":"remote","url":"https://mcp.context7.com/mcp","headers":{"CONTEXT7_API_KEY":"{env:CONTEXT7_API_KEY}"},"enabled":true}}}' > "$HOME/.config/opencode/mcp.local.json"
echo '{"other":true,"mcpServers":{"custom":{"command":"untouched"}}}' > "$HOME/.claude.json"
mkdir -p "$HOME/.config/dotfiles"
echo 'CONTEXT7_API_KEY=demo-key-for-tests' > "$HOME/.config/dotfiles/secrets.env"
./install.sh --mcp >/dev/null
./install.sh --check-mcp >/dev/null
./install.sh --mcp >/dev/null
[ "$(find "$HOME" -name '.claude.json.bak.dotfiles.*' | wc -l)" -eq 1 ]
grep -q untouched "$HOME/.claude.json"
python3 - <<'CHECK'
from pathlib import Path
import json
home = Path.home()
mcp = json.loads((home/'.config/opencode/mcp.local.json').read_text())['mcp']
assert set(mcp) == {'servers'}
claude = json.loads((home/'.claude.json').read_text())['mcpServers']
assert mcp['servers']['playwright']['command'][1:] == claude['playwright']['args']
assert '--isolated' in claude['playwright']['args']
assert (home/'.config/dotfiles/secrets.env').stat().st_mode & 0o777 == 0o600
CHECK
if grep -q demo-key-for-tests "$HOME/.claude.json" "$HOME/.config/opencode/mcp.local.json"; then exit 1; fi
if command -v zsh >/dev/null; then
  unset CONTEXT7_API_KEY
  zsh -fc 'source "$HOME/.zshrc"; [[ "$CONTEXT7_API_KEY" == demo-key-for-tests ]]'
  CONTEXT7_API_KEY=explicit zsh -fc 'source "$HOME/.zshrc"; [[ "$CONTEXT7_API_KEY" == explicit ]]'
  secret="$HOME/.config/dotfiles/secrets.env"
  cp "$secret" "$tmp/before"
  echo 'export CONTEXT7_API_KEY=other-private-value' > "$HOME/env-vars.sh"
  if ./install.sh --secrets </dev/null >"$tmp/log" 2>&1; then exit 1; fi
  cmp "$secret" "$tmp/before"
  if grep -qE 'other-private-value|demo-key-for-tests' "$tmp/log"; then exit 1; fi
  echo 'export DYNAMIC=$(touch "$HOME/ran")' > "$HOME/env-vars.sh"
  if ./install.sh --secrets </dev/null >/dev/null 2>&1; then exit 1; fi
  zsh -fc 'source "$HOME/.zshrc"' 2>/dev/null
  [ ! -e "$HOME/ran" ]
  cmp "$secret" "$tmp/before"
  echo 'export EXTRA_TOKEN="abc 123=foo"' > "$HOME/env-vars.sh"
  ./install.sh --secrets </dev/null >/dev/null
  [ ! -e "$HOME/env-vars.sh" ]
  [ -f "$HOME"/env-vars.sh.bak.dotfiles.*/env-vars.sh ]
  grep -qx 'EXTRA_TOKEN=abc 123=foo' "$secret"
  grep -qx 'CONTEXT7_API_KEY=demo-key-for-tests' "$secret"
  echo 'LITERAL_TEST=$(touch "$HOME/ran")' >> "$secret"
  zsh -fc 'source "$HOME/.zshrc"; [[ "$EXTRA_TOKEN" == "abc 123=foo" && -n "$LITERAL_TEST" ]]'
  [ ! -e "$HOME/ran" ]
  ./install.sh --check-secrets >/dev/null
  mv "$secret" "$tmp/original"
  ln -s "$tmp/original" "$secret"
  if ./install.sh --secrets </dev/null >/dev/null 2>&1; then exit 1; fi
  unlink "$secret"
  mv "$tmp/original" "$secret"
fi
echo '{"mcp":{"context7":{"url":"local"}}}' > "$HOME/.config/opencode/mcp.local.json"
./install.sh --mcp >/dev/null
if ./install.sh --check-mcp >/dev/null; then exit 1; fi
grep -q '"local"' "$HOME/.config/opencode/mcp.local.json"
[ "$(cat "$HOME/.cursor/mcp.json")" = keep ]
if command -v nvim >/dev/null; then
  XDG_CONFIG_HOME="$HOME/.config" XDG_DATA_HOME="$HOME/data" XDG_STATE_HOME="$HOME/state" \
    nvim --headless -i NONE +'lua if vim.v.errmsg ~= "" or vim.fn.maparg("<C-p>", "n") ~= ":find " then vim.cmd("cquit") end' +qa
fi

# Simulate an update without touching the checkout, network or desktop.
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
mkdir "$tmp/upstream"
cp -R install.sh lib "$tmp/upstream/"
mkdir -p "$tmp/upstream/config/shared"
cp -R config/shared/mise "$tmp/upstream/config/shared/"
mkdir -p "$tmp/upstream/config/omarchy"
cp -R config/omarchy/mise "$tmp/upstream/config/omarchy/"
cp config/omarchy/{setup,desktop}.sh "$tmp/upstream/config/omarchy/"
cd "$tmp/upstream"
git init -q
git add .
git -c user.name=test -c user.email=test@example.org commit -qm initial
git clone -q . "$tmp/client"
echo 'echo updated; exit 0' > new.sh
sed -n '1p' install.sh > entry
cat new.sh >> entry
mv entry install.sh
chmod +x install.sh
git -c user.name=test -c user.email=test@example.org commit -qam update
"$tmp/client/install.sh" --update | grep -q updated
echo "Update OK"
. lib/platform.sh
. lib/packages.sh
failures=0
install_failure test >/dev/null
[ "$failures" -eq 1 ]
echo "Failure reporting OK"

# Exercise the installer from a different working directory with a mock Node prefix.
(
  HOST=omarchy
  DOTFILES="$tmp/upstream"
  mkdir -p "$HOME/node prefix/bin"
  printf '#!/bin/sh\nexit 0\n' > "$HOME/node prefix/bin/node"
  printf '#!/bin/sh\nprintf "%%s\\n" "$@" > "$HOME/npm-args"\n' > "$HOME/node prefix/bin/npm"
  chmod +x "$HOME/node prefix/bin/"*
  mise() {
    [ "$PWD" = "$HOME" ] || return 1
    case "$1" in
      exec) shift 4; mise "$@" ;;
      install) shift; printf '%s\n' "$@" > "$HOME/tools" ;;
      which) echo "$HOME/node prefix/bin/node" ;;
      *) return 1 ;;
    esac
  }
  install_development_tools
  grep -qx npm:playwright "$HOME/tools"
  grep -qx flyctl "$HOME/tools"
  grep -qx pnpm "$HOME/tools"
  grep -qx opencode "$HOME/tools"
  grep -Fxq "$HOME/node prefix" "$HOME/npm-args"
  grep -Fxq -- '--allow-scripts=@doist/todoist-cli' "$HOME/npm-args"
)
echo "Shared tools OK"

# No network, installs or writes outside the temporary home.
(
  export HOME="$tmp/apps"
  mkdir -p "$HOME/.local/bin"
  PATH="$HOME/.local/bin:/usr/bin:/bin"
  curl() {
    case "$*" in
      *hypo-labs*) app=scena ;;
      *terminal-browser*) app=terminal-browser ;;
      *shuv1337*) app=rex-rune ;;
      *superlogical*) app=rex ;;
      *) return 1 ;;
    esac
    echo "$app" >> "$HOME/requests"
    printf 'touch "$HOME/.local/bin/%s"; chmod +x "$HOME/.local/bin/%s"\n' "$app" "$app"
  }
  HOST=macos
  install_user_apps
  [ "$(wc -l < "$HOME/requests")" -eq 2 ]
  HOST=omarchy
  DOTFILES="$tmp/upstream"
  . config/omarchy/setup.sh
  install_user_apps
  install_user_apps
  [ "$(wc -l < "$HOME/requests")" -eq 4 ]
)
echo "App installers OK"
