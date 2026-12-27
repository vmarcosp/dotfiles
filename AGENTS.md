# Dotfiles

Personal development environment for three machines on two hosts. One repo, equal machines. `install.sh` is the only ongoing bootstrap.

## Machines

| Machine | Hardware | Host | `DOTFILES_MACHINE` |
|---------|----------|------|--------------------|
| Mac | MacBook on macOS | macOS | `macos` |
| PC | Desktop PC, 1080p 27" monitor at 240 Hz | Omarchy | `omarchy-pc` |
| MacBook (Omarchy) | MacBook Pro 15,4 (T2) running Omarchy, `eDP-1` 2560x1600 at scale 2 | Omarchy | `omarchy-macbook` |

"MacBook" does not mean macOS. One MacBook runs Omarchy. Detect the host first, then the Omarchy profile:

- **macOS**: `uname -s` is `Darwin`
- **Omarchy**: `/usr/share/omarchy` exists or `omarchy` is on `PATH`
- **Omarchy profile**: `~/.config/omarchy/machine` contains `pc` or `macbook`. Missing or unknown values mean `pc`.

From the shell, `echo $DOTFILES_MACHINE` gives the full answer. In scripts, source `lib/platform.sh` and call `machine_name`.

Never assume macOS because this repo used to be Mac-only. Never assume macOS because the hardware is a MacBook. Never edit `/usr/share/omarchy/` (package-owned). User desktop config lives in `config/omarchy/` and is linked into `~/.config`.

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
├── docs/                   # tools, Neovim and backlog
├── tools/                  # Braille previews
├── tests/                  # bootstrap and editor checks
└── .agents/                # rules for this repo only
```

## Omarchy profile

Both Omarchy machines share `config/omarchy/`. The profile picks the per-machine parts.

```
install.sh → ~/.config/omarchy/machine
              ├─ hypr/machine.lua
              ├─ zsh → DOTFILES_MACHINE
              └─ config/omarchy/packages.sh
```

Keyboard is the same on both: `us` + `intl` (dead keys for accents), `~/.XCompose` from `config/omarchy/xcompose/XCompose`, fcitx5 profile `keyboard-us-intl`.

- First run asks the question. Later runs default to the saved answer.
- `OMARCHY_MACHINE=macbook ./install.sh` (or `pc`) skips the prompt.
- To switch a machine's profile, run `OMARCHY_MACHINE=pc ./install.sh` or use `macbook`. Then `hyprctl reload`.

Current per-machine differences:

| Area | omarchy-pc | omarchy-macbook |
|------|------------|-----------------|
| Monitors (`hypr/monitors.lua`) | `HDMI-A-1` 1080p at 240 Hz, scale 1, `GDK_SCALE=1` | `eDP-1` scale 2, `GDK_SCALE=2` |
| Input (`hypr/input.lua`) | Beken ABNT2 board (TTY `br-abnt2`) | Apple internal trackpad sensitivity |
| Look and feel (`hypr/looknfeel.lua`) | Tearing + direct scanout for games | Omarchy defaults |
| Autostart / window rules | qBittorrent, CS2 rules, login layout (Chrome 1, Rex Rune 2, Todoist 3, Discord 4, Hermes 5, Spotify 9) | Login layout (Chrome 1, Rex Rune 2, Todoist 3, Obsidian 4) |

## Where to put a change

| Change applies to | Edit |
|-------------------|------|
| All three machines | `config/shared/**` |
| macos only | `config/macos/**` |
| Both Omarchy machines | `config/omarchy/**` (shared parts) |
| One Omarchy machine | Branch on the profile: `require("hypr.machine")` in Hyprland Lua, `$DOTFILES_MACHINE` in zsh, `OMARCHY_MACHINE` in `install.sh` |

Do not edit `config/omarchy/**` from macOS or `config/macos/**` from Omarchy unless the user asks. Never touch `/usr/share/omarchy/**`.

Omarchy still writes theme state under `~/.config/omarchy/themes`, `themed/`, `plugins/`, and `~/.local/state/omarchy/`. Those stay off git. `~/.config/omarchy/machine` is also local.

## Sync

```
./install.sh --update
```

## Common tasks

- Shell: edit `config/shared/zsh/` plus `config/macos/zsh.zsh` or `config/omarchy/zsh.zsh`, then `exec zsh`. Per-machine: `[[ $DOTFILES_MACHINE == omarchy-macbook ]]`.
- Neovim: `config/shared/nvim/init.lua`. See `docs/neovim.md`.
- Use `/skill-manager` for skills. See `docs/agents.md` for the source directories. Run `./install.sh --skills` to rebuild the links in `~/.agents/skills`. Keep shared rules in `config/shared/agents/rules/`.
- Edit the shared instructions in `config/shared/agents/AGENTS.md`, the OS layer in `config/<host>/agents/AGENTS.md` and the Omarchy device layer in `config/omarchy/agents/<profile>/AGENTS.md`. Private overrides belong in `~/.agents/AGENTS.local.md`. Run `./install.sh --skills` to rebuild the local file. Keep its contents out of Git.
- Keep command instructions in `config/shared/agents/commands/`. The Codex entry for commit-sync lives in `config/shared/codex/skills/commit-sync/`.
- Codex CLI: edit `config/shared/codex/defaults.toml` for fresh installs and shared MCP definitions. Keep `~/.codex/config.toml` private. Never link it to Git. Leave the legacy `config/shared/codex/config.toml` untouched until all three machines have migrated.
- Omarchy desktop: `config/omarchy/hypr/`, `config/omarchy/config/shell.json`, then `hyprctl reload` / `hyprctl configerrors`
- New symlink: `lib/links.sh`, then run `./install.sh --links`

## Packages

- Development tools on all hosts: edit `config/shared/mise/dotfiles.toml`. Local `~/.config/mise/config.toml` overrides shared defaults. Use mise 2026.8.5 or newer for consistent precedence. Install td through the npm bundled with mise Node.
- macOS: Homebrew lists in `config/macos/packages.sh`. Install mise via Homebrew. Load nvm on demand. Keep mise active by default.
- Omarchy: use `config/omarchy/packages.sh` for common packages, AUR and profile extras. Match the apps in `config/omarchy/hypr/autostart.lua`. Omarchy provides mise. Do not install nvm or omarchy-zsh. Use Rex with Rune.
- Koi (`koi`, `yokai`, and the `junji` and `yokai` skills) is one release at one version. `install_koi` in `lib/packages.sh` installs it into `~/.cargo/bin` with the release installer and runs `koi update`. The pin `KOI_VERSION` only seeds a fresh install. The skills land in `config/shared/agents/skills/`, so a new release shows up as a git diff to commit. Do not manage them with `npx skills` (no `.skill-lock.json` entries).
