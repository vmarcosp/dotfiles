#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp/home" PATH="$tmp/bin:/usr/bin"
unset HYPRLAND_INSTANCE_SIGNATURE
cfg="$HOME/.local/share/Steam/userdata/123/730/local/cfg"
mkdir -p "$tmp/bin" "$cfg"
launcher="$tmp/bin/cs2-launch.sh"
ln -s "$PWD/config/omarchy/cs2/cs2-launch.sh" "$launcher"
printf 'original\n' > "$cfg/cs2_video.txt"
printf '#!/bin/sh\nexit 0\n' > "$tmp/bin/omarchy-shell"
printf '#!/bin/sh\nexec "$@"\n' > "$tmp/bin/gamemoderun"
chmod +x "$tmp/bin/"{gamemoderun,omarchy-shell}
bar="$HOME/.local/state/omarchy/toggles/bar-off"
cat > "$tmp/game" <<'GAME'
#!/bin/bash
set -eu
test -e "$HOME/.local/state/omarchy/toggles/bar-off"
test "$VK_DRIVER_FILES" = /usr/share/vulkan/icd.d/nvidia_icd.json
test "$#" = 7
test "$*" = 'path with spaces -freq 240 +fps_max_ui 120 +exec autoexec.cfg'
exit 17
GAME
chmod +x "$tmp/game"
status=0
"$launcher" "$tmp/game" "path with spaces" -freq 240 +fps_max 240 +fps_max_ui 120 +exec autoexec.cfg || status=$?
test "$status" = 17
test ! -e "$bar"
cmp config/omarchy/cs2/cs2_video.txt "$cfg/cs2_video.txt"
grep -qx original "$cfg/cs2_video.txt.pre-dotfiles"
touch "$bar"
"$launcher" true
test -e "$bar"
grep -qx 'fps_max "0"' games/cs2/autoexec.cfg
grep -qx 'cl_crosshair_length "0"' games/cs2/autoexec.cfg
grep -qx 'cl_crosshairdot "1"' games/cs2/autoexec.cfg
