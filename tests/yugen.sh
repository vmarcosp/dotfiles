#!/usr/bin/env bash
# Exercise real Git fetches and both installer profiles without a network or a desktop.
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/repo/config/shared/nvim" "$tmp/bin" "$tmp/home pc"
cp -R install.sh lib "$tmp/repo/"
cd "$tmp/repo"
export PATH="$tmp/bin:$PATH" HOME="$tmp/home pc"
export XDG_CONFIG_HOME="$HOME/config"
printf '#!/bin/sh\necho "$TEST_OS"\n' > "$tmp/bin/uname"
cat > "$tmp/bin/omarchy" <<'SH'
#!/bin/sh
set -eu
[ "$1 $2" = "theme set" ]
echo "$3" >> "$HOME/calls"
SH
chmod +x "$tmp/bin/"*
export TEST_OS=Linux
git init -q "$tmp/upstream"
export GIT_CONFIG_GLOBAL="$tmp/gitconfig"
git config --global url."file://$tmp/upstream".insteadOf https://github.com/bettervim/yugen.nvim.git
ports="$tmp/upstream/ports"
mkdir -p "$ports/rex-rune" "$ports/ghostty"
for mode in dark light; do
  mkdir -p "$ports/omarchy/yugen-$mode/backgrounds"
  touch "$ports/omarchy/yugen-$mode/backgrounds/still-water.png" "$ports/rex-rune/yugen-$mode.toml"
done
touch "$ports/ghostty/Yugen Light" "$ports/ghostty/Yugen Dark"
pin() {
  git -C "$tmp/upstream" add .
  git -C "$tmp/upstream" -c user.name=test -c user.email=test@example.org commit -qm theme
  git -C "$tmp/upstream" rev-parse HEAD >config/shared/nvim/yugen-revision
}
pin
rune="$XDG_CONFIG_HOME/rex-rune"
mkdir -p "$rune"
echo '{"hosts":["keep"],"font_size":17}' >"$rune/workspace.json"
./install.sh --yugen
grep -qx yugen-light "$HOME/calls"
grep -q 'current/theme/ghostty.conf' "$XDG_CONFIG_HOME/ghostty/config"
python3 - "$rune/workspace.json" <<'PY'
import json, sys
from pathlib import Path
file = Path(sys.argv[1])
data = json.loads(file.read_text())
assert data["hosts"] == ["keep"] and data["font_size"] == 17
assert data["match_system_appearance"] and data["terminal_theme"] == "follow_chrome"
assert data["dark_chrome_theme"] == "custom:yugen-dark"
data["match_system_appearance"] = False
file.write_text(json.dumps(data))
PY
cp "$rune/workspace.json" "$tmp/expected"
state="$HOME/.local/state/omarchy/current"
mkdir -p "$state"
echo yugen-dark >"$state/theme.name"
./install.sh --yugen
[ "$(wc -l <"$HOME/calls")" -eq 1 ]
echo changed >"$ports/rex-rune/yugen-dark.toml"
pin
./install.sh --yugen
[ "$(tail -1 "$HOME/calls")" = yugen-dark ]
grep -qx changed "$rune/themes/yugen-dark.toml"
cmp "$tmp/expected" "$rune/workspace.json"
for mode in dark light; do
  test -f "$HOME/.config/omarchy/themes/yugen-$mode/backgrounds/still-water.png"
done
echo gruvbox >"$state/theme.name"
touch "$ports/other"
pin
./install.sh --yugen
[ "$(wc -l <"$HOME/calls")" -eq 2 ]

export TEST_OS=Darwin HOME="$tmp/mac"
export XDG_CONFIG_HOME="$HOME/.config"
mkdir -p "$HOME"
./install.sh --yugen
grep -qx 'theme = light:Yugen Light,dark:Yugen Dark' "$XDG_CONFIG_HOME/ghostty/config"
for mode in Dark Light; do test -f "$XDG_CONFIG_HOME/ghostty/themes/Yugen $mode"; done
echo 'theme = custom' > "$XDG_CONFIG_HOME/ghostty/config"
./install.sh --yugen
grep -qx 'theme = custom' "$XDG_CONFIG_HOME/ghostty/config"
echo "Yugen OK"
