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
echo 'Codex config OK'
