# shellcheck shell=bash
install_macos() {
  # shellcheck disable=SC1091
  . "$DOTFILES/config/macos/packages.sh"

  if ! command -v brew >/dev/null && [ ! -x /opt/homebrew/bin/brew ] && [ ! -x /usr/local/bin/brew ]; then
    log "Installing Homebrew"
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  fi
  if [ -x /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [ -x /usr/local/bin/brew ]; then
    eval "$(/usr/local/bin/brew shellenv)"
  fi

  log "Updating Homebrew"
  brew update

  log "Installing formulae"
  brew install "${MACOS_FORMULAE[@]}"
  log "Installing casks"
  brew install --cask "${MACOS_CASKS[@]}"
  log "Installing Nerd Fonts"
  brew install --cask "${MACOS_FONTS[@]}"
  mkdir -p "$HOME/.nvm"
  [ -d /Applications/Arc.app ] || warn "Arc is disabled in Homebrew. Install it separately if available."
  command -v pidof >/dev/null || warn "pidof is disabled in Homebrew."

}
