#!/usr/bin/env bash
# Exercise the locked upstream through the real bootstrap with no network access.
set -euo pipefail
cd "$(dirname "$0")/.."
. tests/scena-fixture.sh
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp/home" GIT_CONFIG_NOSYSTEM=1 GIT_ALLOW_PROTOCOL=file
unset CODEX_HOME XDG_CONFIG_HOME MISE_CONFIG_DIR MISE_GLOBAL_CONFIG_FILE
mkdir -p "$HOME" "$tmp/repo" "$tmp/bin"
touch "$tmp/bin/omarchy"
chmod +x "$tmp/bin/omarchy"
export PATH="$tmp/bin:$PATH"
cp -R install.sh lib config games "$tmp/repo/"
cd "$tmp/repo"
lock=config/shared/agents/.skill-lock.json
upstream="$tmp/upstream"
prepare_scena_fixture "$upstream"
skill="$HOME/.local/share/dotfiles/agents/skills/scena-self-host"
cache="$HOME/.local/share/dotfiles/scena-skills"
first=$(git -C "$upstream" rev-parse HEAD)
run() { ./install.sh "$@" </dev/null >/dev/null; }

# Migrate the former shared link. A caller's Git environment must stay untouched.
mkdir -p "$(dirname "$skill")"
ln -s "$PWD/config/shared/agents/skills/scena-self-host" "$skill"
git init -q "$tmp/caller"
echo staged > "$tmp/caller/draft"
git -C "$tmp/caller" add draft
cp "$tmp/caller/.git/index" "$tmp/index"
GIT_DIR="$tmp/caller/.git" GIT_WORK_TREE="$tmp/caller" GIT_INDEX_FILE="$tmp/caller/.git/index" run --links
cmp "$tmp/index" "$tmp/caller/.git/index"
[ ! -e "$tmp/caller/.agents" ]
grep -qx first "$skill/SKILL.md"
old=$(readlink "$skill")
[ "$old" = "$cache/$first/.agents/skills/scena-self-host" ]
cp "$lock" "$tmp/old-lock"

# Publishing a new version cannot change the active skill until an explicit pin.
src="$upstream/.agents/skills/scena-self-host"
echo second > "$src/SKILL.md"
mkdir "$src/assets"
echo asset > "$src/assets/example"
git -C "$upstream" add .
git -C "$upstream" -c user.name=test -c user.email=test@example.org commit -qm second
second=$(git -C "$upstream" rev-parse HEAD)
run --skills
cmp "$lock" "$tmp/old-lock"
grep -qx first "$skill/SKILL.md"
HOME="$tmp/publisher" python3 lib/scena_skill.py --pin "$second" >/dev/null
cp "$lock" "$tmp/new-lock"
run --dry-run
[ ! -d "$cache/$second" ]
mv "$upstream" "$tmp/offline"
if run --skills 2>/dev/null; then exit 1; fi
[ "$(readlink "$skill")" = "$old" ]
grep -qx first "$skill/SKILL.md"
mv "$tmp/offline" "$upstream"

# A mismatched tree cannot replace a working version or enter the cache.
sed "s/$first/$second/" "$tmp/old-lock" > "$lock"
if run --skills 2>/dev/null; then exit 1; fi
[ ! -e "$cache/$second" ]
[ "$(readlink "$skill")" = "$old" ]
cp "$tmp/new-lock" "$lock"
run --skills
cmp "$src/SKILL.md" "$skill/SKILL.md"
cmp "$src/assets/example" "$skill/assets/example"
mv "$upstream" "$tmp/offline"
run --skills
run --check
cmp "$lock" "$tmp/new-lock"
[ -f "$old/SKILL.md" ]

# Check mode reports both cache corruption and unrelated link drift.
echo changed > "$skill/SKILL.md"
unlink "$HOME/.agents/skills/forge"
if ./install.sh --check >"$tmp/check" 2>&1; then exit 1; fi
grep -q scena-self-host "$tmp/check"
grep -q skills/forge "$tmp/check"
grep -qx changed "$skill/SKILL.md"
echo "Scena skill OK"
