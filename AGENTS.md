# Dotfiles

Personal development environment for two machines. `install.sh` is the only ongoing bootstrap.

## Machines

| Machine | Hardware | Host | `DOTFILES_MACHINE` |
|---------|----------|------|--------------------|
| Mac | VTEX MacBook | macOS | `macos` |
| PC | Desktop PC, 1080p 27" monitor at 240 Hz | Omarchy | `omarchy-pc` |

Detect the host before editing.

- **macOS**: `uname -s` is `Darwin`
- **Omarchy**: `/usr/share/omarchy` exists or `omarchy` is on `PATH`

From the shell, `echo $DOTFILES_MACHINE` gives the full answer. In scripts, source `lib/platform.sh` and call `machine_name`.

Never edit `/usr/share/omarchy/` (package-owned). User desktop config lives in `config/omarchy/` and is linked into `~/.config`.

```
dotfiles/
├── install.sh              # all machines: packages + symlinks (idempotent)
├── lib/                    # platform, links, inventory, packages, MCP
├── config/
│   ├── shared/             # shell, mise, Neovim, Git, agents, bin
│   ├── macos/              # packages.sh, setup.sh, shell
│   └── omarchy/            # packages.sh, setup.sh, desktop.sh, Hyprland, shell
├── games/cs2/              # Steam configs
├── assets/                 # history and wallpapers
├── docs/                   # setup, tools, agents and Neovim
├── tools/                  # Braille previews
├── tests/                  # bootstrap and editor checks
└── .agents/                # rules for this repo only
```

## Omarchy PC

The PC uses HDMI-A-1 at 1080p, 240 Hz and scale 1. Hyprland uses the Brazilian ABNT2 keyboard layout with dead keys and the fcitx5 profile `keyboard-br`. The TTY uses `br-abnt2`.

Login starts qBittorrent and opens Chrome on workspace 1, Rex Rune on 2, Hermes on 3, Discord on 4 and Todoist on 5. Spotify, Steam and CS2 open on workspace 6 when launched manually. CS2 uses tearing and direct scanout.

## Where to put a change

| Change applies to | Edit |
|-------------------|------|
| Both machines | `config/shared/**` |
| macos only | `config/macos/**` |
| Omarchy PC | `config/omarchy/**` |

Do not edit `config/omarchy/**` from macOS or `config/macos/**` from Omarchy unless the user asks. Never touch `/usr/share/omarchy/**`.

Omarchy still writes theme state under `~/.config/omarchy/themes`, `themed/`, `plugins/`, and `~/.local/state/omarchy/`. Those stay off git.

## Sync

```
./install.sh --update
```

## Common tasks

- Shell: edit `config/shared/zsh/` plus `config/macos/zsh.zsh` or `config/omarchy/zsh.zsh`, then `exec zsh`.
- Neovim: `config/shared/nvim/init.lua`. See `docs/neovim.md`.
- Use `/skill-manager` for skills. See `docs/agents.md` for the source directories. Run `./install.sh --skills` to rebuild the links in `~/.agents/skills`. Keep shared rules in `config/shared/agents/rules/`.
- Edit the shared instructions in `config/shared/agents/AGENTS.md` and the OS layer in `config/<host>/agents/AGENTS.md`. Private overrides belong in `~/.agents/AGENTS.local.md`. Run `./install.sh --skills` to rebuild the local file. Keep its contents out of Git.
- Keep command instructions in `config/shared/agents/commands/`. The Codex entry for commit-sync lives in `config/shared/codex/skills/commit-sync/`.
- Codex CLI: edit `config/shared/codex/defaults.toml` for fresh installs and shared MCP definitions. Keep `~/.codex/config.toml` private. Never link it to Git.
- Omarchy desktop: `config/omarchy/hypr/`, `config/omarchy/config/shell.json`, then `hyprctl reload` / `hyprctl configerrors`
- New symlink: `lib/links.sh`, then run `./install.sh --links`

## Packages

- Development tools on all hosts: edit `config/shared/mise/dotfiles.toml`. Local `~/.config/mise/config.toml` overrides shared defaults. Use mise 2026.8.5 or newer for consistent precedence. Install td through the npm bundled with mise Node.
- macOS: Homebrew lists in `config/macos/packages.sh`. Install mise via Homebrew. Load nvm on demand. Keep mise active by default.
- Omarchy: use `config/omarchy/packages.sh` for system and AUR packages. Match the apps in `config/omarchy/hypr/autostart.lua`. Omarchy provides mise. Do not install nvm or omarchy-zsh. Use Rex with Rune.
- Koi (`koi`, `yokai`, and the `junji` and `yokai` skills) is one release at one version. `install_koi` in `lib/packages.sh` installs it into `~/.cargo/bin` with the release installer and runs `koi update`. The pin `KOI_VERSION` only seeds a fresh install. The skills land in `config/shared/agents/skills/`, so a new release shows up as a git diff to commit. Do not manage them with `npx skills` (no `.skill-lock.json` entries).
