# shellcheck shell=bash
# Keep generated links out of the checkout. Bash 3.2 ships on macOS.
link_local_skills() {
  local shared="$DOTFILES/config/shared/agents"
  local view="$HOME/.local/share/dotfiles/agents"
  local private="$HOME/.local/share/dotfiles/private-skills"
  local browser="$HOME/.local/share/terminal-browser/app/skills/default/terminal-browser"
  local src dir name path old item
  local -a roots=("$shared/skills") sources=()
  roots+=("$DOTFILES/config/$HOST/agents/skills" "$private")
  for dir in "${roots[@]}"; do
    for src in "$dir"/*; do
      case "$src" in "$shared/skills/richview"|"$shared/skills/terminal-browser"|"$shared/skills/synced") continue ;; esac
      if [ -f "$src/SKILL.md" ]; then sources+=("$src"); fi
    done
  done
  if [ -f "$browser/SKILL.md" ]; then sources+=("$browser"); fi

  # Fail before changing the view if two active scopes claim the same name.
  local names="/"
  for src in "${sources[@]}"; do
    name="${src##*/}"
    case "$names" in *"/$name/"*) warn "Duplicate skill: $name" >&2; return 1 ;; esac
    names="$names$name/"
    path="$view/skills/$name"
    if [ -e "$path" ] && [ ! -L "$path" ]; then
      warn "Preserved unmanaged skill: $path" >&2
      return 1
    fi
  done

  for item in .skill-lock.json agents commands rules; do
    backup_then_link "$shared/$item" "$view/$item" generated
  done
  for path in "$HOME/AGENTS.md" "$HOME/.codex/AGENTS.md" "$HOME/.claude/CLAUDE.md" "$HOME/.config/opencode/AGENTS.md"; do
    backup_then_link "$view/AGENTS.md" "$path" generated
  done
  # Remove obsolete per-client links only when this checkout owns the missing target.
  for path in "$HOME/.codex/skills"/* "$HOME/.config/opencode/commands"/*.md; do
    [ -L "$path" ] && [ ! -e "$path" ] || continue
    old="$(readlink "$path")"
    case "$old" in
      "$DOTFILES/config/shared/codex/skills/${path##*/}"|"$shared/commands/${path##*/}") retire_skill "$path" ;;
    esac
  done
  for src in "${sources[@]}"; do
    path="$view/skills/${src##*/}"
    if [ -L "$path" ] && [ "$(readlink "$path")" != "$src" ]; then
      retire_skill "$path"
    fi
    backup_then_link "$src" "$path"
  done
  for path in "$view/skills"/*; do
    [ -L "$path" ] || continue
    case "$names" in *"/${path##*/}/"*) continue ;; esac
    retire_skill "$path"
  done
  backup_then_link "$view" "$HOME/.agents" generated
  backup_then_link "$view/skills" "$HOME/.claude/skills" generated
}

retire_skill() {
  local path="$1" old
  old="$(readlink "$path")"
  case "$old" in
    "$DOTFILES"/config/shared/codex/skills/*|"$DOTFILES"/config/shared/agents/commands/*) ;;
    "$DOTFILES"/config/*/agents/skills/*|"$HOME"/.local/share/dotfiles/private-skills/*|"$HOME"/.local/share/terminal-browser/app/skills/default/terminal-browser) ;;
    *) warn "Preserved unmanaged link: $path" >&2; return 1 ;;
  esac
  case "$MODE" in
    --dry-run) printf 'Unlink %s\n' "$path" ;;
    --check) warn "Stale skill: $path"; failures=$((failures+1)) ;;
    --links|--install|--skills) unlink "$path" ;;
    *) return 1 ;;
  esac
}
