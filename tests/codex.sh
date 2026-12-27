#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp/home" CODEX_HOME="$tmp/local codex"
unset OPENCODE_CONFIG CLAUDE_CONFIG_DIR
mkdir -p "$tmp/repo/config/shared/codex" "$CODEX_HOME" "$HOME"
cp -R lib "$tmp/repo/"
cp config/shared/codex/defaults.toml "$tmp/repo/config/shared/codex/"
cd "$tmp/repo"
local_file="$CODEX_HOME/config.toml"
legacy="$PWD/config/shared/codex/config.toml"
cat > "$legacy" <<'TOML'
# Keep this comment
[projects."/test/repo"]
trust_level = "trusted"
[mcp_servers.custom]
command = "private"
TOML
cp "$legacy" "$tmp/before"
ln -s "$legacy" "$local_file"
python3 lib/codex_config.py --dry-run
if python3 lib/codex_config.py --check; then exit 1; fi
[ -L "$local_file" ]
python3 lib/codex_config.py --links
[ ! -L "$local_file" ]
cmp "$tmp/before" "$local_file"
cmp "$tmp/before" "$CODEX_HOME"/config.toml.bak.dotfiles.*/config.toml
python3 lib/mcp.py --mcp >/dev/null
python3 lib/mcp.py --check-mcp >/dev/null
grep -qx '# Keep this comment' "$local_file"
grep -qx 'trust_level = "trusted"' "$local_file"
grep -qx 'command = "private"' "$local_file"
cp "$local_file" "$tmp/after"
python3 lib/mcp.py --mcp >/dev/null
cmp "$tmp/after" "$local_file"
cmp "$tmp/before" "$legacy"
printf '\n[mcp_servers.playwright]\ncommand = "custom"\n' >> "$local_file"
cp "$local_file" "$tmp/invalid"
if python3 lib/mcp.py --mcp >/dev/null 2>&1; then exit 1; fi
cmp "$tmp/invalid" "$local_file"
printf '[mcp_servers.playwright]\ncommand = "custom"\n' > "$local_file"
python3 lib/mcp.py --mcp >/dev/null
if python3 lib/mcp.py --check-mcp >/dev/null; then exit 1; fi
grep -qx 'command = "custom"' "$local_file"
grep -Fxq '[mcp_servers.context7]' "$local_file"
mv "$local_file" "$tmp/other"
ln -s "$tmp/other" "$local_file"
if python3 lib/codex_config.py --links 2>/dev/null; then exit 1; fi
[ -L "$local_file" ]
# An older checkout still links to a tracked file removed during a pull.
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
git init -q
git add -f "$legacy"
git -c user.name=test -c user.email=test@example.org commit -qm legacy
git clone -q . "$tmp/client"
git rm -q "$legacy"
git -c user.name=test -c user.email=test@example.org commit -qm retire
export CODEX_HOME="$tmp/upgrade"
mkdir "$CODEX_HOME"
ln -s "$tmp/client/config/shared/codex/config.toml" "$CODEX_HOME/config.toml"
git -C "$tmp/client" pull -q --ff-only
[ ! -e "$CODEX_HOME/config.toml" ]
cp -R lib "$tmp/client/"
python3 "$tmp/client/lib/codex_config.py" --dry-run
[ -L "$CODEX_HOME/config.toml" ]
python3 "$tmp/client/lib/codex_config.py" --links
[ ! -L "$CODEX_HOME/config.toml" ]
cmp "$tmp/before" "$CODEX_HOME/config.toml"
cmp "$tmp/before" "$CODEX_HOME"/config.toml.bak.dotfiles.*/config.toml
mkdir "$tmp/no-history"
ln -s "$PWD/shared/codex/config.toml" "$tmp/no-history/config.toml"
if CODEX_HOME="$tmp/no-history" python3 lib/codex_config.py --links 2>/dev/null; then exit 1; fi
[ -L "$tmp/no-history/config.toml" ]
echo 'Codex config OK'
