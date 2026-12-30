# Dotfiles repo

Check `$DOTFILES_MACHINE` before editing. The VTEX MacBook runs macOS (`macos`). The desktop runs Omarchy (`omarchy-pc`). See the root `AGENTS.md` for the layout and symlinks.

- `config/shared/` — both machines
- `config/macos/` — Darwin only
- `config/omarchy/` — desktop PC, including Hyprland and shell.json
- `install.sh` — bootstrap for both machines
- `.agents/` — this folder; only while working in this repo
- `config/shared/agents/` — global skills/rules linked to `~/.agents`, `~/.claude`, `~/.codex/AGENTS.md`

Never edit `/usr/share/omarchy/`.
