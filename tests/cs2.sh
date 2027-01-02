#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp/home" PATH="$tmp/bin:/usr/bin"
unset HYPRLAND_INSTANCE_SIGNATURE
export CS2_COMPETITIVE=0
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

# A forced exit must only restore the containers still using our test values.
export XDG_STATE_HOME="$tmp/state"
state="$XDG_STATE_HOME/dotfiles/cs2-weights"
mkdir -p "$(dirname "$state")"
cat > "$tmp/bin/docker" <<'DOCKER'
#!/bin/bash
set -eu
[[ $1 == --context && $2 == default ]]
shift 2
case $1 in
  inspect)
    case $4 in
      hermes-rebecca) echo "$first true 0" ;;
      frigate) echo "$second true 1024" ;;
      *) [[ ! -e "$HOME/busy" ]] && cat "$HOME/$4" ;;
    esac ;;
  ps) [[ ! -e "$HOME/busy" ]] || echo "${4#id=}" ;;
  update)
    [[ $2 == --cpu-shares ]]
    if [[ $3 == 512 ]]; then exit 1; fi
    [[ ! -e "$HOME/offline" && ! -e "$HOME/offline-$4" ]]
    echo "$3" > "$HOME/$4" ;;
  *) exit 1 ;;
esac
DOCKER
chmod +x "$tmp/bin/docker"
first=$(printf '%064d' 1)
second=$(printf '%064d' 2)
export first second
echo 256 > "$HOME/$first"
echo 700 > "$HOME/$second"
printf '%s 256\n%s 512\n' "$first" "$second" > "$state"
touch "$HOME/offline"
# A failed atomic replacement must leave the original journal intact.
cp "$state" "$tmp/original-state"
ln -s /usr/bin/false "$tmp/bin/mv"
if config/omarchy/cs2/competitive.sh restore; then exit 1; fi
cmp "$state" "$tmp/original-state"
if compgen -G "$state.*" >/dev/null; then exit 1; fi
unlink "$tmp/bin/mv"
if config/omarchy/cs2/competitive.sh restore; then exit 1; fi
test -s "$state"
unlink "$HOME/offline"
touch "$HOME/busy"
if config/omarchy/cs2/competitive.sh restore; then exit 1; fi
test -s "$state"
unlink "$HOME/busy"
config/omarchy/cs2/competitive.sh restore
test ! -e "$state"
grep -qx 1024 "$HOME/$first"
grep -qx 700 "$HOME/$second"

# A retry must preserve a manual change on an already restored container.
echo 256 > "$HOME/$first"
echo 512 > "$HOME/$second"
printf '%s 256\n%s 512\n' "$first" "$second" > "$state"
touch "$HOME/offline-$second"
if config/omarchy/cs2/competitive.sh restore; then exit 1; fi
test "$(cat "$state")" = "$second 512"
grep -qx 1024 "$HOME/$first"
echo 256 > "$HOME/$first"
unlink "$HOME/offline-$second"
config/omarchy/cs2/competitive.sh restore
grep -qx 256 "$HOME/$first"
grep -qx 1024 "$HOME/$second"
test ! -e "$state"

# Simulate a failure on the second update, then run the service's stop hook.
sed 's|/sys/fs/cgroup/system.slice|$HOME|' config/omarchy/cs2/competitive.sh > "$tmp/competitive.sh"
for id in "$first" "$second"; do
  mkdir "$HOME/docker-$id.scope"
  echo 100 > "$HOME/docker-$id.scope/cpu.weight"
  echo 1024 > "$HOME/$id"
done
if bash "$tmp/competitive.sh" 99999999; then exit 1; fi
grep -qx 256 "$HOME/$first"
bash "$tmp/competitive.sh" restore
grep -qx 1024 "$HOME/$first"
grep -qx 1024 "$HOME/$second"
test ! -e "$state"

# Temperature changes disable identity mode. Roll back even on SIGTERM during setup.
PYTHONPATH=config/omarchy/cs2 python3 -B - <<'PY'
from contextlib import ExitStack
from unittest.mock import Mock, call, patch
import color

for interrupted in (False, True):
    replies = ["6000", "100", "true", "", SystemExit() if interrupted else "", "", "", ""]
    with patch.object(color, "sunset", side_effect=replies) as sunset:
        try:
            with ExitStack() as cleanup:
                color.apply_tint(cleanup, 5300, 98)
        except SystemExit:
            assert interrupted
        assert sunset.call_args_list[-3:] == [
            call("gamma", "100"), call("temperature", "6000"), call("identity", "true")
        ]

# hyprctl can exit successfully while the daemon rejects a setter.
error = "Invalid gamma value (should be in range 0-90%)"
replies = ["6000", "85", "true", "ok", error, "ok", "ok", "ok"]
with patch.object(color.subprocess, "check_output", side_effect=replies) as hyprctl:
    try:
        with ExitStack() as cleanup:
            color.apply_tint(cleanup, 5300, 98)
    except RuntimeError as exc:
        assert error in str(exc)
    else:
        raise AssertionError("invalid gamma accepted")
    assert [c.args[0][2:] for c in hyprctl.call_args_list[-3:]] == [
        ["gamma", "85"], ["temperature", "6000"], ["identity", "true"]
    ]

events = Mock()
events.recv.return_value = b"activewindow>>"
windows = [b'{"class":"cs2"}', b'{}', b'{"class":"steam_app_730"}']
with (
    patch.object(color.select, "select", side_effect=[([events], [], [])] * 2 + [([1], [], [])]),
    patch.object(color.subprocess, "check_output", side_effect=windows),
    patch.object(color, "sunset", side_effect=["6000", "100", "true", "", "", "", "", ""] * 2),
    patch.object(color, "vibrance") as vibrance,
):
    color.watch(1, events, color.PROFILES["3"])
    assert vibrance.call_args_list == [call(410), call(0)] * 2
PY
