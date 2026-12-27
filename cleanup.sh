#!/usr/bin/env bash
# Temporary migration. Delete this file once all existing machines have migrated.
set -euo pipefail
DOTFILES="$(cd "$(dirname "$0")" && pwd)"
. "$DOTFILES/lib/platform.sh"
HOST="$(host_name)"
MODE="${1:---apply}"
usage() {
  cat <<'EOF'
Usage: ./cleanup.sh [--dry-run|--links]
  --dry-run  List retired links and packages without making changes.
  --links    Archive only links owned by this checkout.
  No flag    Archive links and remove retired packages on Omarchy.
             Without an interactive terminal, show a preview instead.
EOF
}
if [ "$#" -gt 1 ]; then usage >&2; exit 2; fi
case "$MODE" in
  --help|-h) usage; exit 0 ;;
  --dry-run|--links|--apply) ;;
  *) usage >&2; exit 2 ;;
esac
if [ ! -t 0 ] && [ "$MODE" = --apply ]; then MODE=--dry-run; fi
case "$HOST" in
  macos) profile=macos ;;
  omarchy)
    profile="$(cat "$OMARCHY_MACHINE_FILE" 2>/dev/null || true)"
    case "$profile" in
      pc|macbook) ;;
      *) warn "Run ./install.sh --links to save the machine profile first."; exit 1 ;;
    esac ;;
  *) warn "Unsupported host"; exit 1 ;;
esac
log "Cleanup $profile ($MODE)"

# Retire only links created by this checkout. Leave local files and other targets alone.
retire_link() {
  local dest="$HOME/$1" src="$DOTFILES/$2" backup
  if [ ! -L "$dest" ] || [ "$(readlink "$dest")" != "$src" ]; then
    return 0
  fi
  case "$MODE" in
    --dry-run) printf 'Archive link: %s\n' "$dest"; return 0 ;;
  esac
  backup="$(mktemp -d "${dest}.bak.dotfiles.XXXXXXXX")"
  log "Archiving $dest in $backup"
  mv "$dest" "$backup/"
}

retire_links() {
  local name dir
  for dir in bin .local/bin; do
    retire_link "$dir/notification" "config/$HOST/bin/notification"
    retire_link "$dir/notification" "$HOST/bin/notification"
    for name in agent-dispatch pr-artifact vps-tunnel; do
      retire_link "$dir/$name" "shared/bin/$name"
    done
    if [ "$HOST" = macos ]; then
      for name in awake theme; do retire_link "$dir/$name" "macos/bin/$name"; done
    fi
  done
  if [ "$HOST" = macos ]; then
    for name in config yugen.conf; do
      retire_link "Library/Application Support/com.mitchellh.ghostty/$name" "macos/ghostty/$name"
    done
  else
    retire_link .config/ghostty/config omarchy/ghostty/config
    for name in pc macbook; do
      retire_link .config/ghostty/machine.conf "omarchy/ghostty/$name.conf"
    done
  fi
  for name in agents commands rules skills; do
    retire_link ".cursor/$name" "shared/agents/$name"
  done
  retire_link .cursor/hooks.json shared/cursor/hooks.json
  retire_link .gemini/config/skills shared/agents/skills
}

cleanup_omarchy() {
  local pkg
  local -a candidates=(ollama-cuda ollama) installed=()
  if ! pgrep -x ghostty >/dev/null && [ "$(xdg-terminal-exec --print-id)" = foot.desktop ]; then
    candidates+=(ghostty ghostty-shell-integration)
  elif pacman -Qq ghostty >/dev/null 2>&1; then
    warn "Keeping Ghostty while running or until Foot is the default."
  fi
  if [ "$profile" = pc ]; then
    candidates+=(obs-studio)
    if ! pgrep -x 'tmux(: server|: client)?' >/dev/null && [ -z "${TMUX:-}" ]; then
      candidates+=(tmux)
    fi
    if ! pgrep -x retroarch >/dev/null; then
      candidates+=(retroarch retroarch-assets-glui retroarch-assets-ozone retroarch-assets-xmb retroarch-joypad-autoconfig-git)
    fi
  fi
  for pkg in "${candidates[@]}"; do
    if pacman -Qq "$pkg" >/dev/null 2>&1; then installed+=("$pkg"); fi
  done
  [ "${#installed[@]}" -gt 0 ] || return 0
  pacman -R --print "${installed[@]}"
  if [ "$MODE" = --dry-run ]; then return 0; fi

  sudo -v
  if [ "$profile" = pc ] && pacman -Qq obs-studio >/dev/null 2>&1; then
    if systemctl --user cat iphone-webcam.service 2>/dev/null | grep 'ExecStart=/usr/bin/obs ' >/dev/null; then
      systemctl --user disable --now iphone-webcam.service
    fi
    if pgrep -u "$UID" -x obs >/dev/null; then
      pkill -TERM -u "$UID" -x obs
      for ((i=0; i<30; i++)); do
        pgrep -u "$UID" -x obs >/dev/null || break
        sleep 1
      done
    fi
    if pgrep -x obs >/dev/null; then warn "OBS is still running."; return 1; fi
  fi
  if pacman -Qq ollama >/dev/null 2>&1; then
    sudo systemctl disable --now ollama.service
  fi
  sudo pacman -R "${installed[@]}"
}

retire_links
if [ "$HOST" = omarchy ] && [ "$MODE" != --links ]; then cleanup_omarchy; fi
