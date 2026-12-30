# Shared by install.sh and zsh. Safe in bash and zsh.
# DOTFILES must be set by the caller.
# host_name selects the config directory. machine_name sets DOTFILES_MACHINE.

is_macos() { [ "$(uname -s)" = Darwin ]; }
is_linux() { [ "$(uname -s)" = Linux ]; }
is_omarchy() { [ -d /usr/share/omarchy ] || command -v omarchy >/dev/null 2>&1; }

host_name() {
  if is_macos; then
    printf '%s\n' macos
  elif is_omarchy; then
    printf '%s\n' omarchy
  elif is_linux; then
    printf '%s\n' linux
  else
    printf '%s\n' unknown
  fi
}

machine_name() {
  local host
  host="$(host_name)"
  if [ "$host" = omarchy ]; then
    printf '%s\n' omarchy-pc
  else
    printf '%s\n' "$host"
  fi
}

log() { printf '\n\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\n\033[1;33m!!\033[0m %s\n' "$*"; }

resolve_dotfiles() {
  if [ -n "${DOTFILES:-}" ] && [ -d "$DOTFILES/lib" ]; then
    printf '%s\n' "$DOTFILES"
    return 0
  fi
  local candidate
  for candidate in \
    "${HOME}/Work/dev/dotfiles" \
    "${HOME}/Work/dotfiles" \
    "${HOME}/projects/dotfiles" \
    "${HOME}/dotfiles"; do
    if [ -d "$candidate/lib" ]; then
      printf '%s\n' "$candidate"
      return 0
    fi
  done
  return 1
}
