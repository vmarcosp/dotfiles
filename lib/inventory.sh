# shellcheck shell=bash
inventory() {
  local tool skill
  log "Shared mise tools"
  cat "$DOTFILES/config/shared/mise/dotfiles.toml"
  if [ "$HOST" = omarchy ]; then
    OMARCHY_MACHINE="${OMARCHY_MACHINE:-$(omarchy_profile)}"
    log "omarchy-$OMARCHY_MACHINE"
    cat "$DOTFILES/config/omarchy/mise/omarchy.toml"
    for tool in rex-rune flyctl; do command -v "$tool" || printf "Missing: %s\n" "$tool"; done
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
    printf '%s\n' /Applications/*.app "$HOME"/Applications/*.app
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
  for skill in "$DOTFILES"/config/shared/agents/skills/*; do
    if [ -f "$skill/SKILL.md" ]; then
      basename "$skill"
    else
      printf 'Unavailable: %s\n' "$skill"
    fi
  done
  if command -v mise >/dev/null; then mise ls --installed || warn "mise ls failed"; fi
  if command -v npm >/dev/null; then npm ls -g --depth=0 || warn "npm ls failed"; fi
}
