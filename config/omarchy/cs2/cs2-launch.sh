#!/usr/bin/env bash
# Steam: ~/Work/config/scripts/cs2-launch.sh %command% -fullscreen -w 1920 -h 1080 -freq 240 -nojoy +exec autoexec.cfg
set -euo pipefail
dir=$(dirname "$(realpath "$0")")
steam="$HOME/.local/share/Steam"
bar="$HOME/.local/state/omarchy/toggles/bar-off"

# Drop the old Steam cap. autoexec.cfg owns the game limit.
args=()
while (( $# )); do
  if [[ $1 == +fps_max && ${2:-} == 240 ]]; then
    shift 2
  else
    args+=("$1")
    shift
  fi
done
(( ${#args[@]} )) || exit 2

# Don't guess the account on shared Steam installations.
shopt -s nullglob
videos=("$steam"/userdata/*/730/local/cfg/cs2_video.txt)
if (( ${#videos[@]} == 1 )) && [[ ! -L ${videos[0]} ]]; then
  video=${videos[0]}
  if ! cmp -s "$dir/cs2_video.txt" "$video"; then
    [[ -e $video.pre-dotfiles ]] || cp -p "$video" "$video.pre-dotfiles"
    cp "$dir/cs2_video.txt" "$video"
  fi
fi

sync_bar() {
  omarchy-shell -q omarchy.bar syncHidden || true
}

cleanup() {
  if [[ -n ${watcher:-} ]]; then
    kill "$watcher" 2>/dev/null || true
    wait "$watcher" || true
  fi
  if [[ ${restore_bar:-} == yes ]]; then
    unlink "$bar" 2>/dev/null || true
    sync_bar
  fi
}
trap cleanup EXIT
if [[ ! -e $bar ]] && command -v omarchy-shell >/dev/null; then
  mkdir -p "$(dirname "$bar")"
  touch "$bar"
  restore_bar=yes
  sync_bar
fi
if [[ -n ${HYPRLAND_INSTANCE_SIGNATURE:-} ]] && command -v uvx >/dev/null; then
  python3 "$dir/color.py" "$$" &
  watcher=$!
fi

# Keep Docker changes outside Steam's process tree so cleanup survives a forced exit.
if [[ ${CS2_COMPETITIVE:-1} == 1 && -S /var/run/docker.sock ]] && command -v docker >/dev/null; then
  systemd-run --user --collect --unit=cs2-competitive \
    --property="ExecStopPost=\"$dir/competitive.sh\" restore" \
    "$dir/competitive.sh" "$$" || echo "CS2: competitive mode unavailable" >&2
fi

export DISABLE_LAYER_MESA_DEVICE_SELECT=1
export VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/nvidia_icd.json
export VK_DRIVER_FILES="$VK_ICD_FILENAMES"
export __GL_SHADER_DISK_CACHE=1
export __GL_SHADER_DISK_CACHE_SKIP_CLEANUP=1
export __GL_SHADER_DISK_CACHE_SIZE=10737418240
export __GL_SHADER_DISK_CACHE_PATH="$steam/steamapps/shadercache/730"
export __GL_SYNC_TO_VBLANK=0

if command -v gamemoderun >/dev/null; then
  args=(gamemoderun "${args[@]}")
fi
# Keep the wrapper alive so EXIT restores the desktop.
"${args[@]}"
