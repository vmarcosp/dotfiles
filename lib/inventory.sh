# shellcheck shell=bash
inventory_runtimes() (
  # A project can select a different Node. Report the same context as install.sh.
  cd "$HOME" || exit 1
  if command -v mise >/dev/null; then
    log "Active mise tools at HOME (version, source, requested version)"
    mise ls --current || warn "Cannot list active mise tools"
    log "Installed mise versions"
    mise ls --installed || warn "Cannot list installed mise tools"
  fi
  if ! command -v npm >/dev/null; then return 0; fi
  log "Global packages for npm on PATH"
  npm ls -g --depth=0 || warn "Cannot list global npm packages"
  local node prefix
  if command -v mise >/dev/null; then
    node="$(mise which node 2>/dev/null || true)"
    if [ -n "$node" ] && [ -x "$node" ]; then
      prefix="${node%/bin/node}"
      if [ "$prefix" != "$(npm prefix -g 2>/dev/null || true)" ]; then
        log "Global packages for mise Node ($prefix)"
        npm ls -g --depth=0 --prefix "$prefix" || warn "Cannot list mise Node packages"
      fi
    fi
  fi
  if [ "$HOST" = macos ]; then
    for prefix in "${NVM_DIR:-$HOME/.nvm}"/versions/node/*; do
      [ -d "$prefix/lib/node_modules" ] || continue
      log "Global packages for nvm (${prefix##*/})"
      npm ls -g --depth=0 --prefix "$prefix" || warn "Cannot list nvm packages"
    done
  fi
)

inventory() {
  local tool skill app
  log "Shared mise tools"
  cat "$DOTFILES/config/shared/mise/dotfiles.toml"
  if [ "$HOST" = omarchy ]; then
    OMARCHY_MACHINE="${OMARCHY_MACHINE:-$(omarchy_profile)}"
    log "omarchy-$OMARCHY_MACHINE"
    cat "$DOTFILES/config/omarchy/mise/omarchy.toml"
    for tool in rex-rune flyctl; do command -v "$tool" || printf "Missing: %s\n" "$tool"; done
    log "Login workspaces (current windows can move after login)"
    if command -v lua >/dev/null; then
      python3 "$DOTFILES/lib/login_inventory.py" "$OMARCHY_MACHINE" || warn "Cannot check login layout"
    else
      warn "Install Lua to check the login layout"
    fi
  else
    log macos
  fi
  . "$DOTFILES/config/$HOST/packages.sh"
  if [ "$HOST" = macos ]; then
    printf 'Formula: %s\n' "${MACOS_FORMULAE[@]}"
    printf 'Cask: %s\n' "${MACOS_CASKS[@]}" "${MACOS_FONTS[@]}"
    if command -v brew >/dev/null; then
      log "Installed via Homebrew"
      brew list --versions
    fi
    log "Applications"
    for app in /Applications/*.app "$HOME"/Applications/*.app; do
      if [ -d "$app" ]; then printf '%s\n' "$app"; fi
    done
  else
    printf 'Omarchy: %s\n' "${OMARCHY_PACKAGES[@]}"
    printf 'AUR: %s\n' "${OMARCHY_AUR_PACKAGES[@]}"
    if command -v pacman >/dev/null; then
      log "Explicit packages"
      pacman -Qe
    fi
  fi
  log "Commands on PATH"
  for tool in git zsh nvim lazygit rex node npm pnpm bun uv mise gh td pi playwright scena codex claude opencode koi yokai terminal-browser; do
    command -v "$tool" || printf 'Missing: %s\n' "$tool"
  done
  log "Skills"
  for skill in "$HOME"/.agents/skills/*; do
    if [ -f "$skill/SKILL.md" ]; then
      basename "$skill"
    else
      printf 'Unavailable: %s\n' "$skill"
    fi
  done
  inventory_runtimes
}
