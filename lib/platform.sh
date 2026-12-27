# Shared by install.sh and zsh. Safe in bash and zsh.
# DOTFILES must be set by the caller.
#
# Three machines, two hosts:
#   macos            MacBook on macOS
#   omarchy-pc       desktop PC on Omarchy
#   omarchy-macbook  MacBook Pro (T2) on Omarchy
# host_name picks the repo folder (config/macos/ or config/omarchy/). machine_name adds the
# Omarchy profile that install.sh saves in ~/.config/omarchy/machine.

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

OMARCHY_MACHINE_FILE="$HOME/.config/omarchy/machine"

# pc or macbook. Missing or unknown values fall back to pc, like hypr/machine.lua.
omarchy_profile() {
  local profile=""
  [ -f "$OMARCHY_MACHINE_FILE" ] && profile="$(tr -d '[:space:]' <"$OMARCHY_MACHINE_FILE")"
  case "$profile" in
    pc|macbook) printf '%s\n' "$profile" ;;
    *) printf '%s\n' pc ;;
  esac
}

machine_name() {
  local host
  host="$(host_name)"
  if [ "$host" = omarchy ]; then
    printf 'omarchy-%s\n' "$(omarchy_profile)"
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
