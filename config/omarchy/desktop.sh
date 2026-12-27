# shellcheck shell=bash
configure_omarchy_chrome_font() {
  [ -x /usr/bin/google-chrome-stable ] && command -v dconf >/dev/null || return 0

  local config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/omarchy/chrome"
  local applications="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
  local profile="$config_dir/dconf-profile"
  local temporary
  mkdir -p "$config_dir"
  dconf compile "$config_dir/dconf" "$DOTFILES/config/omarchy/chrome/dconf"
  temporary=$(mktemp "$config_dir/.dconf-profile.XXXXXX")
  {
    if [ -r /etc/dconf/profile/user ]; then
      cat /etc/dconf/profile/user
      printf '\n'
    else
      printf 'user-db:user\n'
    fi
    printf 'file-db:%s/dconf\n' "$config_dir"
  } >"$temporary"
  mv -f "$temporary" "$profile"

  # Keep the packaged desktop entry and its actions, adding the font profile
  # only to Chrome's launch commands. Desktop Exec uses two levels of escaping.
  local profile_arg="$profile" name stock_desktop line
  profile_arg="${profile_arg//%/%%}"
  profile_arg="${profile_arg//\\/\\\\\\\\}"
  profile_arg="${profile_arg//\"/\\\\\"}"
  profile_arg="${profile_arg//\$/\\\\\$}"
  profile_arg="${profile_arg//\`/\\\\\`}"
  for name in google-chrome.desktop com.google.Chrome.desktop; do
    stock_desktop="/usr/share/applications/$name"
    [ -r "$stock_desktop" ] || continue
    temporary=$(mktemp "$config_dir/.desktop.XXXXXX")
    while IFS= read -r line; do
      case "$line" in
        'Exec=/usr/bin/google-chrome-stable'|'Exec=/usr/bin/google-chrome-stable '*)
          printf 'Exec=env "DCONF_PROFILE=%s" %s\n' "$profile_arg" "${line#Exec=}"
          ;;
        *) printf '%s\n' "$line" ;;
      esac
    done <"$stock_desktop" >"$temporary"
    mv -f "$temporary" "$config_dir/$name"
    backup_then_link "$config_dir/$name" "$applications/$name"
  done
}

# fcitx5 rewrites its profile on exit (replacing any symlink), so copy it with
# the daemon stopped instead of linking.
sync_fcitx5_profile() {
  local src="$DOTFILES/config/omarchy/fcitx5/profile"
  local dest="$HOME/.config/fcitx5/profile"
  if [ -f "$dest" ] && cmp -s "$src" "$dest"; then
    command -v omarchy-restart-xcompose >/dev/null && omarchy-restart-xcompose || true
    return 0
  fi
  log "Writing fcitx5 profile (keyboard-us-intl)"
  systemctl --user stop omarchy-fcitx5.service 2>/dev/null || true
  pkill -x fcitx5 2>/dev/null || true
  mkdir -p "$(dirname "$dest")"
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    mv "$dest" "$(mktemp -d "${dest}.bak.dotfiles.XXXXXXXX")/"
  fi
  cp "$src" "$dest"
  systemctl --user start omarchy-fcitx5.service 2>/dev/null || true
}


configure_desktop() {
  if command -v gsettings >/dev/null; then
    gsettings set org.gnome.desktop.interface font-name 'Inter 11'
    gsettings set org.gnome.desktop.interface document-font-name 'Inter 11'
    gsettings set org.gnome.desktop.interface text-scaling-factor 1.0
  fi
  configure_omarchy_chrome_font

  sync_fcitx5_profile
}
