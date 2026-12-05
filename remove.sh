#!/usr/bin/env bash
# Retire the old tmux setup on the current machine, preserving its files.
set -euo pipefail
DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$DOTFILES/lib/platform.sh"
DRY_RUN=false
case "${1:-}" in
  --dry-run) DRY_RUN=true ;;
  -h|--help) echo 'Usage: ./remove.sh [--dry-run]'; exit 0 ;;
  '') ;;
  *) echo 'Usage: ./remove.sh [--dry-run]' >&2; exit 1 ;;
esac
backup_root="${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/tmux-cleanup-$(date +%Y%m%d-%H%M%S)-$$"
backup() {
  local path="$1" relative="$2"
  [ -e "$path" ] || [ -L "$path" ] || return 0
  printf '  backup %s -> %s/%s\n' "$path" "$backup_root" "$relative"
  if ! $DRY_RUN; then
    mkdir -p "$backup_root/$(dirname "$relative")"
    mv "$path" "$backup_root/$relative"
  fi
}
log "Retiring tmux on $(machine_name) ($($DRY_RUN && echo preview || echo apply))"
if command -v systemctl >/dev/null && systemctl --user show-environment >/dev/null 2>&1; then
  if systemctl --user list-unit-files tmux-resurrect.timer --no-legend 2>/dev/null | grep -q 'tmux-resurrect.timer'; then
    echo '  disable tmux-resurrect.timer'
    $DRY_RUN || systemctl --user disable --now tmux-resurrect.timer
  fi
fi
if command -v crontab >/dev/null; then
  cron="$(crontab -l 2>/dev/null || true)"
  if printf '%s\n' "$cron" | grep -Eiq '^[^#].*(tmux-resurrect|resurrect-save|tmux.*/scripts/save\.sh)'; then
    echo '  remove tmux resurrect cron entries (original saved in backup)'
    if ! $DRY_RUN; then
      mkdir -p "$backup_root"
      printf '%s\n' "$cron" > "$backup_root/crontab"
      printf '%s\n' "$cron" | awk 'BEGIN {IGNORECASE=1} /^[[:space:]]*#/ {print; next} {line=tolower($0); if (line !~ /tmux-resurrect|resurrect-save|tmux.*\/scripts\/save\.sh/) print}' | crontab -
    fi
  fi
fi
backup "$HOME/.config/systemd/user/tmux-resurrect.timer" systemd/tmux-resurrect.timer
backup "$HOME/.config/systemd/user/tmux-resurrect.service" systemd/tmux-resurrect.service
if ! $DRY_RUN && command -v systemctl >/dev/null && systemctl --user show-environment >/dev/null 2>&1; then systemctl --user daemon-reload; fi
backup "$HOME/.tmux.conf" home/tmux.conf
backup "${XDG_CONFIG_HOME:-$HOME/.config}/tmux" config/tmux
backup "$HOME/.tmux" home/tmux
backup "${XDG_CONFIG_HOME:-$HOME/.config}/better-tmux" config/better-tmux
backup "${XDG_DATA_HOME:-$HOME/.local/share}/tmux" data/tmux
backup "$HOME/.local/bin/better-tmux" bin/better-tmux
backup "$HOME/.config/omarchy/hooks/theme-set.d/refresh-better-tmux" hooks/refresh-better-tmux
for path in "$HOME/bin/agent-watch" "$HOME/.local/bin/agent-watch"; do
  if [ -L "$path" ] && [ "$(readlink "$path")" = "$DOTFILES/shared/bin/agent-watch" ]; then
    backup "$path" "links/$(basename "$(dirname "$path")")-agent-watch"
  fi
done
if [ "$(host_name)" = macos ] && command -v brew >/dev/null; then
  echo '  Homebrew: uninstall tmux and reattach-to-user-namespace if installed'
  if ! $DRY_RUN; then
    for package in tmux reattach-to-user-namespace; do
      if brew list --formula "$package" >/dev/null 2>&1; then brew uninstall "$package" || warn "Could not uninstall $package; check Homebrew dependencies"; fi
    done
  fi
fi
log "Done. Backups, if any: $backup_root"
