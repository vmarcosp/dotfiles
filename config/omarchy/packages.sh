# Omarchy provides Hyprland, mise and the desktop runtime.
OMARCHY_PACKAGES=(
  # Shell, editing, fonts and dictation
  zsh foot neovim lazygit jq ripgrep eza zoxide fzf fd bat btop fastfetch
  starship tldr dua-cli wl-clipboard fcitx5 wtype voxtype-bin
  ttf-space-mono-nerd inter-font ttf-ibm-plex
  # Development and network
  git curl wget python clang ruby lua51 luarocks tree-sitter-cli lsof libwebp
  docker docker-buildx docker-compose lazydocker gnupg openssh tailscale ufw
  # Desktop
  1password 1password-cli chromium hermes-desktop obsidian spotify
  evince libreoffice-fresh localsend nautilus xournalpp qbittorrent
  # Media and games
  gpu-screen-recorder imagemagick imv kdenlive moonlight-qt mpv pinta
  jellyfin-server jellyfin-web steam yt-dlp
)

OMARCHY_AUR_PACKAGES=(
  google-chrome todoist-appimage
  bazarr prowlarr-bin radarr-bin sonarr-bin sunshine-bin
)

case "${OMARCHY_MACHINE:?select the Omarchy profile first}" in
  pc) ;;
  macbook) OMARCHY_PACKAGES+=(obs-studio retroarch tmux) ;;
  *) return 1 ;;
esac
