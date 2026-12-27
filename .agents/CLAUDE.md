# Dotfiles repo

This repository serves three machines on two hosts: `macos` (MacBook on macOS), `omarchy-pc` (desktop PC), and `omarchy-macbook` (MacBook Pro running Omarchy). A MacBook is not always macOS. Detect the host (`uname`, `/usr/share/omarchy`), then the Omarchy profile (`~/.config/omarchy/machine` or `$DOTFILES_MACHINE`) before you edit. Layout, profile mechanism, and symlink map: root `AGENTS.md`.

- `config/shared/` — all three machines
- `config/macos/` — Darwin only
- `config/omarchy/` — both Omarchy machines: Hyprland, Omarchy shell.json
- `require("hypr.machine")` — one Omarchy machine only
- `install.sh` — ongoing bootstrap on all machines; asks pc|macbook on Omarchy
- `.agents/` — this folder; only while working in this repo
- `config/shared/agents/` — global skills/rules linked to `~/.agents`, `~/.claude`, `~/.codex/AGENTS.md`

Never edit `/usr/share/omarchy/`.
