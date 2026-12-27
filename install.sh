#!/usr/bin/env bash
# Bootstrap this repo on macOS or Omarchy. Idempotent: safe to re-run after git pull.
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1091
. "$DOTFILES/lib/platform.sh"

usage() {
  cat <<'EOF'
Usage: ./install.sh [option]
  (no option)      Install packages and apply this checkout
  --update         Fast-forward the current branch and run the new installer
  --links          Apply links and local configuration without packages
  --skills         Rebuild agent instructions and skill links
  --secrets        Set up local credentials and open the editor
  --mcp            Add missing MCP servers
  --inventory      List tools, active versions and agent configuration
  --dry-run        Preview link and configuration changes
  --check          Verify links and generated configuration
  --check-secrets  Validate local credentials without printing values
  --check-mcp      Compare local MCP definitions with shared defaults
EOF
}

MODE="--install"
if [ "$#" -eq 1 ]; then MODE="$1"; fi
if [ "$#" -gt 1 ]; then usage >&2; exit 2; fi
case "$MODE" in
  -h|--help) usage; exit 0 ;;
  --update)
    git -C "$DOTFILES" -c pull.rebase=false pull --ff-only
    exec "$DOTFILES/install.sh" ;;
esac

HOST="$(host_name)"
case "$HOST" in
  macos|omarchy) ;;
  *) warn "Unsupported host: $HOST"; exit 1 ;;
esac

# Handle standalone commands before loading any package or desktop code.
case "$MODE" in
  --check-secrets) exec python3 "$DOTFILES/lib/local_env.py" "$MODE" ;;
  --secrets)
    python3 "$DOTFILES/lib/local_env.py" "$MODE"
    if [ -t 0 ] && [ -t 1 ]; then
      editor=vi
      if command -v nvim >/dev/null; then editor=nvim; fi
      "$editor" -u NONE -n -i NONE "$HOME/.config/dotfiles/secrets.env"
      python3 "$DOTFILES/lib/local_env.py" --check-secrets
      echo "Open a new terminal and restart your agents."
    fi
    exit 0 ;;
  --inventory|--mcp|--check-mcp)
    . "$DOTFILES/lib/mcp.sh"
    if [ "$MODE" = --inventory ]; then
      . "$DOTFILES/lib/inventory.sh"
      inventory
    elif [ "$MODE" = --mcp ]; then
      python3 "$DOTFILES/lib/local_env.py" "$MODE"
    fi
    ensure_local_mcp "$MODE"
    exit 0 ;;
  --install|--links|--skills|--check|--dry-run) ;;
  *) usage >&2; exit 2 ;;
esac

. "$DOTFILES/lib/links.sh"
. "$DOTFILES/lib/skills.sh"
log "Dotfiles: $DOTFILES ($HOST)"
failures=0
machine="$HOST"
if [ "$HOST" = omarchy ]; then
  resolve_omarchy_machine
  machine="omarchy-$OMARCHY_MACHINE"
fi

# Report all drift in check mode. Stop on the first failed write.
run_config() {
  python3 "$@" "$MODE" || {
    if [ "$MODE" != --check ]; then return 1; fi
    failures=$((failures + 1))
  }
}

# Detach old links before package installation can fail or start another app.
if [ "$MODE" != --skills ]; then run_config "$DOTFILES/lib/codex_config.py"; fi
if [ "$MODE" = --install ] || [ "$MODE" = --links ]; then
  python3 "$DOTFILES/lib/local_env.py" "$MODE"
  if [ "$HOST" = omarchy ]; then
    mkdir -p "$(dirname "$OMARCHY_MACHINE_FILE")"
    printf '%s\n' "$OMARCHY_MACHINE" >"$OMARCHY_MACHINE_FILE"
  fi
fi

if [ "$MODE" = --install ]; then
  . "$DOTFILES/lib/packages.sh"
  . "$DOTFILES/lib/mcp.sh"
  . "$DOTFILES/config/$HOST/setup.sh"
  case "$HOST" in
    macos) install_macos ;;
    omarchy) install_omarchy_pkgs ;;
  esac
  install_oh_my_zsh
  install_user_apps
fi

run_config "$DOTFILES/lib/agents.py" "$machine"
if [ "$MODE" = --skills ]; then link_local_skills; exit 0; fi
link_shared
link_local_skills
link_cs2_cfgs
if [ "$HOST" = omarchy ]; then link_omarchy; fi
if [ "$MODE" != --install ]; then
  exit "$((failures > 0))"
fi

install_development_tools
log "Installing Neovim plugins and parsers"
DOTFILES_NVIM_SETUP=1 nvim --headless -i NONE \
  +'lua if vim.v.errmsg ~= "" or not vim.g.dotfiles_parsers_ready then vim.cmd("cquit") end' +qa ||
  install_failure "Neovim setup incomplete. Check :Lazy and :checkhealth."
ensure_local_mcp
if [ "$HOST" = omarchy ]; then configure_desktop; fi

install_koi

if ! command -v rex >/dev/null 2>&1; then
  warn "Rex is not on PATH; install Rex on this machine."
fi
if [ "$HOST" = omarchy ] && ! command -v rex-rune >/dev/null 2>&1; then
  warn "Rex Rune is not on PATH; install the Rune client on this machine."
fi

log "Machine=$(machine_name)"
if command -v td >/dev/null; then
  log "Todoist CLI is installed. Sign in once with: td auth login"
else
  warn "Todoist CLI (td) is not on PATH yet."
fi
if [ "$HOST" = omarchy ]; then
  if command -v hyprctl >/dev/null; then
    hyprctl reload >/dev/null || true
    hyprctl configerrors || true
  fi
fi
log "Restart the shell (exec zsh) to pick up the new config."
if [ "$failures" -gt 0 ]; then
  warn "Incomplete installation ($failures failures). Review warnings above."
  exit 1
fi
