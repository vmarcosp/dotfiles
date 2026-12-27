#!/usr/bin/env bash
# Bootstrap this repo on macOS or Omarchy. Idempotent: safe to re-run after git pull.
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1091
. "$DOTFILES/lib/platform.sh"

MODE="${1:---install}"
if [ "$#" -gt 1 ]; then exit 2; fi
case "$MODE" in
  --update)
    git -C "$DOTFILES" -c pull.rebase=false pull --ff-only
    exec "$DOTFILES/install.sh" ;;
  --install|--links|--skills|--secrets|--check-secrets|--mcp|--check-mcp|--check|--dry-run|--inventory) ;;
  *)
    echo 'Usage: ./install.sh [--update|--links|--skills|--secrets|--check-secrets|--mcp|--check-mcp|--check|--dry-run|--inventory]'
    [ "$MODE" = --help ] && exit 0
    exit 2 ;;
esac
HOST="$(host_name)"
case "$HOST" in
  macos|omarchy) ;;
  *) warn "Unsupported host: $HOST"; exit 1 ;;
esac
for module in links skills packages mcp inventory; do
  . "$DOTFILES/lib/$module.sh"
done
. "$DOTFILES/config/$HOST/setup.sh"
case "$MODE" in
  --secrets|--check-secrets|--mcp|--links|--install)
    python3 "$DOTFILES/lib/local_env.py" "$MODE" ;;
esac
case "$MODE" in
  --check-secrets) exit 0 ;;
  --secrets)
    if [ -t 0 ] && [ -t 1 ]; then
      editor=vi
      if command -v nvim >/dev/null; then editor=nvim; fi
      "$editor" -u NONE -n -i NONE "$HOME/.config/dotfiles/secrets.env"
      python3 "$DOTFILES/lib/local_env.py" --check-secrets
      echo "Open a new terminal and restart your agents."
    fi
    exit 0 ;;
  --inventory) inventory; ensure_local_mcp --inventory; exit 0 ;;
  --mcp|--check-mcp) ensure_local_mcp "$MODE"; exit 0 ;;
esac

resolve_omarchy_machine() {
  local saved="$OMARCHY_MACHINE_FILE"
  local choice="${OMARCHY_MACHINE:-}"
  local default=""

  if [ -z "$choice" ] && [ -f "$saved" ]; then
    default="$(tr -d '[:space:]' <"$saved")"
  fi

  if [ -z "$choice" ]; then choice="$default"; fi
  if [ -z "$choice" ]; then
    case "$MODE:${DOTFILES_MACHINE:-}" in
      --check:omarchy-*|--dry-run:omarchy-*) choice="${DOTFILES_MACHINE#omarchy-}" ;;
    esac
  fi
  if [ -z "$choice" ] && [ -t 0 ]; then
    printf 'Esta máquina Omarchy é pc ou macbook? '
    read -r choice || true
  fi

  case "$choice" in
    pc|macbook) ;;
    *)
      warn "Máquina Omarchy inválida: '${choice:-}'. Use pc ou macbook (ou OMARCHY_MACHINE=macbook)."
      exit 1
      ;;
  esac

  OMARCHY_MACHINE="$choice"
  log "Omarchy machine: $choice"
}

log "Dotfiles: $DOTFILES ($HOST)"
failures=0
if [ "$HOST" = omarchy ]; then
  resolve_omarchy_machine
  if [ "$MODE" = --install ] || [ "$MODE" = --links ]; then
    mkdir -p "$(dirname "$OMARCHY_MACHINE_FILE")"
    printf '%s\n' "$OMARCHY_MACHINE" >"$OMARCHY_MACHINE_FILE"
  fi
fi

if [ "$MODE" = --install ]; then
  case "$HOST" in
    macos) install_macos ;;
    omarchy) install_omarchy_pkgs ;;
  esac
  install_oh_my_zsh
  install_user_apps
fi

machine="$HOST"
if [ "$HOST" = omarchy ]; then machine="omarchy-$OMARCHY_MACHINE"; fi
python3 "$DOTFILES/lib/agents.py" "$machine" "$MODE"
if [ "$MODE" = --skills ]; then link_local_skills; exit 0; fi
python3 "$DOTFILES/lib/codex_config.py" "$MODE"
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
