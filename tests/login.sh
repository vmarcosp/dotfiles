#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
export XDG_DATA_HOME="$tmp/user" XDG_DATA_DIRS="$tmp/share"
mkdir -p "$XDG_DATA_HOME/applications" "$XDG_DATA_DIRS/applications"
touch "$XDG_DATA_HOME/applications/dev.shuv.rex-rune.desktop"
touch "$XDG_DATA_DIRS/applications/spotify.desktop"
cat > "$tmp/hyprctl" <<'CMD'
#!/bin/sh
[ "$*" = "-j clients" ] && [ -z "$OFFLINE" ] || exit 1
cat <<'JSON'
[
  {"initialClass":"Spotify","workspace":{"id":9},"title":"PRIVATE"},
  {"initialClass":"dev.shuv.rex-rune","workspace":{"id":2}},
  {"initialClass":"com.nousresearch.hermes","workspace":{"id":5}},
  {"initialClass":"chrome-discord.com__channels","workspace":{"id":4}},
  {"initialClass":"md.obsidian.Obsidian","workspace":{"id":7}}
]
JSON
CMD
chmod +x "$tmp/hyprctl"
export PATH="$tmp:$PATH" OFFLINE=''
python3 lib/login_inventory.py pc > "$tmp/pc"
python3 lib/login_inventory.py macbook > "$tmp/macbook"
[ "$(wc -l < "$tmp/pc")" -eq 6 ]
[ "$(wc -l < "$tmp/macbook")" -eq 4 ]
for profile in pc macbook; do
  grep -Fxq 'dev.shuv.rex-rune.desktop: launcher found, expected 2, now 2' "$tmp/$profile"
  grep -Fxq 'todoist.desktop: launcher missing, expected 3, now no matching window' "$tmp/$profile"
  if grep -q PRIVATE "$tmp/$profile"; then exit 1; fi
done
grep -Fxq 'spotify.desktop: launcher found, expected 9, now 9' "$tmp/pc"
grep -Fxq 'hermes-desktop.desktop: launcher missing, expected 5, now 5' "$tmp/pc"
grep -Fxq 'Discord.desktop: launcher missing, expected 4, now 4' "$tmp/pc"
grep -Fxq 'obsidian.desktop: launcher missing, expected 4, now 7' "$tmp/macbook"
OFFLINE=yes python3 lib/login_inventory.py pc > "$tmp/offline"
grep -q 'session unavailable' "$tmp/offline"
echo 'Login inventory OK'
