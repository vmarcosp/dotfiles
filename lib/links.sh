# shellcheck shell=bash
# Replace dest with a symlink to src. Real files/dirs are moved aside first.
backup_then_link() {
  local src="$1" dest="$2"
  if [ ! -e "$src" ]; then
    warn "skip link, missing source: $src"
    return 1
  fi
  if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
    return 0
  fi
  case "$MODE" in
    --check) warn "Link differs: $dest -> $src"; failures=$((failures + 1)); return 0 ;;
    --dry-run) printf '%s -> %s\n' "$dest" "$src"; return 0 ;;
  esac
  mkdir -p "$(dirname "$dest")"
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    local bak
    bak="$(mktemp -d "${dest}.bak.dotfiles.XXXXXXXX")"
    log "Backing up $dest -> $bak/"
    mv "$dest" "$bak/"
  fi
  ln -s "$src" "$dest"
}

link_bin() {
  local src="$DOTFILES/config/$1/bin/$2"
  backup_then_link "$src" "$HOME/bin/$2"
  backup_then_link "$src" "$HOME/.local/bin/$2"
}

link_shared() {
  log "Linking shared config"
  backup_then_link "$DOTFILES/config/shared/mise/dotfiles.toml" "${MISE_CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/mise}/conf.d/dotfiles.toml"
  backup_then_link "$DOTFILES/config/shared/git/.gitconfig" "$HOME/.gitconfig"
  backup_then_link "$DOTFILES/config/shared/zsh/.zshrc" "$HOME/.zshrc"
  backup_then_link "$DOTFILES/config/shared/nvim" "$HOME/.config/nvim"
  backup_then_link "$DOTFILES/config/shared/agents" "$HOME/.agents"
  backup_then_link "$DOTFILES/config/shared/agents/AGENTS.md" "$HOME/AGENTS.md"
  backup_then_link "$DOTFILES/config/shared/agents/AGENTS.md" "$HOME/.codex/AGENTS.md"
  backup_then_link "$DOTFILES/config/shared/codex/config.toml" "$HOME/.codex/config.toml"
  backup_then_link "$DOTFILES/config/shared/agents/AGENTS.md" "$HOME/.claude/CLAUDE.md"
  backup_then_link "$DOTFILES/config/shared/claude/settings.json" "$HOME/.claude/settings.json"
  backup_then_link "$DOTFILES/config/shared/agents/agents" "$HOME/.claude/agents"
  backup_then_link "$DOTFILES/config/shared/agents/skills" "$HOME/.claude/skills"
  backup_then_link "$DOTFILES/config/shared/agents/commands" "$HOME/.claude/commands"
  backup_then_link "$DOTFILES/config/shared/agents/rules" "$HOME/.claude/rules"
  backup_then_link "$DOTFILES/config/shared/claude/workflows" "$HOME/.claude/workflows"

  backup_then_link "$DOTFILES/config/shared/opencode/plugins" "$HOME/.opencode/plugins"
  backup_then_link "$DOTFILES/config/shared/opencode/tui.jsonc" "$HOME/.config/opencode/tui.jsonc"
  backup_then_link "$DOTFILES/config/shared/opencode/tui.jsonc" "$HOME/.config/opencode/tui.json"
  backup_then_link "$DOTFILES/config/shared/opencode/themes" "$HOME/.config/opencode/themes"
  backup_then_link "$DOTFILES/config/shared/opencode/opencode.json" "$HOME/.config/opencode/opencode.json"

  link_bin shared worktree
  link_bin shared pnpx
}

# CS2 reads cfgs from the game cfg dir and from userdata/.../730/local/cfg.
# Neither path is XDG; skip silently if Steam/CS2 is not installed on this host.
link_cs2_cfgs() {
  local src name steam_root cfg dest linked=0
  [ -d "$DOTFILES/games/cs2" ] || return 0

  for src in "$DOTFILES/games/cs2/"*.cfg; do
    [ -f "$src" ] || continue
    name="$(basename "$src")"

    for steam_root in \
      "$HOME/.local/share/Steam" \
      "$HOME/.steam/steam" \
      "$HOME/Library/Application Support/Steam"
    do
      [ -d "$steam_root" ] || continue

      cfg="$steam_root/steamapps/common/Counter-Strike Global Offensive/game/csgo/cfg"
      if [ -d "$cfg" ]; then
        backup_then_link "$src" "$cfg/$name"
        linked=1
      fi

      for dest in "$steam_root"/userdata/*/730/local/cfg; do
        [ -d "$dest" ] || continue
        backup_then_link "$src" "$dest/$name"
        linked=1
      done
    done
  done

  if [ "$linked" -eq 1 ]; then
    log "Found Steam cfg directories"
  fi
}

link_macos() {
  log "Linking macOS config"
  link_bin macos notification
}

link_omarchy() {
  log "Linking Omarchy config"
  backup_then_link "$DOTFILES/config/omarchy/config/xdg-terminals.list" "$HOME/.config/xdg-terminals.list"
  backup_then_link "$DOTFILES/config/omarchy/mise/omarchy.toml" "${MISE_CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/mise}/conf.d/omarchy.toml"
  backup_then_link "$DOTFILES/config/omarchy/hypr" "$HOME/.config/hypr"

  backup_then_link "$DOTFILES/config/omarchy/config/shell.json" "$HOME/.config/omarchy/shell.json"
  backup_then_link "$DOTFILES/config/omarchy/config/shell.toml" "$HOME/.config/omarchy/shell.toml"
  backup_then_link "$DOTFILES/config/omarchy/config/defaults/agent" "$HOME/.config/omarchy/defaults/agent"
  backup_then_link "$DOTFILES/config/omarchy/config/branding" "$HOME/.config/omarchy/branding"
  backup_then_link "$DOTFILES/config/omarchy/config/extensions/omarchy-menu.jsonc" \
    "$HOME/.config/omarchy/extensions/omarchy-menu.jsonc"

  backup_then_link "$DOTFILES/config/omarchy/hooks/font-set.d/keep-split-fonts" \
    "$HOME/.config/omarchy/hooks/font-set.d/keep-split-fonts"

  backup_then_link "$DOTFILES/config/omarchy/fontconfig/fonts.conf" \
    "$HOME/.config/fontconfig/fonts.conf"
  backup_then_link "$DOTFILES/config/omarchy/fontconfig/conf.d/51-ui-fonts.conf" \
    "$HOME/.config/fontconfig/conf.d/51-ui-fonts.conf"

  backup_then_link "$DOTFILES/config/omarchy/gtk/settings.ini" "$HOME/.config/gtk-3.0/settings.ini"
  backup_then_link "$DOTFILES/config/omarchy/gtk/settings.ini" "$HOME/.config/gtk-4.0/settings.ini"

  backup_then_link "$DOTFILES/config/omarchy/xcompose/XCompose" "$HOME/.XCompose"

  link_bin omarchy notification
}

link_local_skills() {
  local src
  local -a paths=("$HOME/.local/share/terminal-browser/app/skills/default/terminal-browser")
  if [ "$HOST" = omarchy ] && [ "$OMARCHY_MACHINE" = macbook ]; then
    paths+=("$HOME/vtex-agents-skills/skills/richview")
  fi
  for src in "${paths[@]}"; do
    if [ -f "$src/SKILL.md" ]; then
      backup_then_link "$src" "$DOTFILES/config/shared/agents/skills/${src##*/}"
    fi
  done
}
