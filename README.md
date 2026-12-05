<div align="center">

# ~/dotfiles

Everything I use day to day on my macOS and Omarchy machines. From skills to tool configurations and custom scripts.

[Overview](#overview) · [Tools](#tools) · [Skills](#skills) · [Install](#install) · [What's inside](#whats-inside)

</div>

---

## Overview

One repo for the three machines I code on:

| Machine | What it is |
|:--------|:-----------|
| `macos` | MacBook on macOS |
| `omarchy-pc` | Desktop PC on Omarchy |
| `omarchy-macbook` | MacBook Pro running Omarchy |

Both Omarchy boxes share `omarchy/`. `install.sh` asks which one it's on (`pc` or `macbook`), saves the answer in `~/.config/omarchy/machine`, and Hyprland, Ghostty, and zsh (`$DOTFILES_MACHINE`) branch on it.

Edit files here. `install.sh` symlinks them into place and installs packages. Idempotent — safe to run again after every `git pull`.

## Tools

What gets configured, not a full package dump:

| Area | What |
|:-----|:-----|
| Shell | zsh, oh-my-zsh, host-specific extras in `macos/zsh.zsh` or `omarchy/zsh.zsh` |
| Editor | Neovim — lazy.nvim, yugen on Mac, live Omarchy theme on Omarchy |
| Terminal | Ghostty — yugen on Mac, Omarchy theme on Omarchy |
| Multiplexer | Rex (Rune client on Omarchy) |
| Git | `.gitconfig` |
| Agents | Skills, rules, and hooks for Cursor, Claude Code, and opencode |
| macOS | Homebrew formulae, casks, and Nerd Fonts via `macos/packages.sh` |

MCP configs stay local (`~/.cursor/mcp.json`, `~/.config/opencode/mcp.local.json`). This repo does not ship secrets.

## Skills

Live in [`shared/agents/skills/`](shared/agents/skills/) and link into every agent home on install.

| Skill | Use it for |
|:------|:-----------|
| `/adr` | Record an architecture decision |
| `/review` | Review a delivered change against its contracts |
| `/pr-explainer` | Walk a PR in rounds — overview, Q&A, quiz |
| `/my-voice` | Rewrite prose in my voice |
| `/humanizer` | Strip chatbot tells from a draft |
| `/nous` | Act on Nous review threads on a local doc |
| `/notification` | Desktop ping when an agent needs you |
| `todoist-cli` | Tasks via the `td` CLI |
| `context7-mcp` | Fetch current library docs via Context7 |
| `writing-great-skills` | Reference for authoring skills well |

## Install

```sh
git clone https://github.com/vmarcosp/dotfiles ~/dotfiles
cd ~/dotfiles && ./install.sh
```

That installs packages for the detected host, clones oh-my-zsh plugins if needed, and links config into `~`. On Omarchy it asks `pc` or `macbook` the first time; `OMARCHY_MACHINE=macbook ./install.sh` skips the prompt.

**Day to day:**

```sh
git pull && ./install.sh
exec zsh
```

On Omarchy: `chsh -s /usr/bin/zsh` if you want zsh as login shell. Skip the `omarchy-zsh` package — it fights this `.zshrc`.

Agent context for this repo: [AGENTS.md](AGENTS.md).

## What's inside

```
dotfiles/
├── install.sh              # packages + symlinks (all machines)
├── lib/platform.sh         # host + machine detection
├── shared/                 # all machines
│   ├── zsh/ nvim/ git/
│   ├── agents/             # skills, rules → ~/.agents, ~/.cursor, ~/.claude
│   ├── claude/ cursor/ opencode/
│   └── bin/
├── macos/                  # Homebrew, Ghostty (yugen), mac scripts
└── omarchy/                # both Omarchy machines: Hyprland, Ghostty, shell.json, desktop hooks
```

MIT

To retire the previous tmux setup on each machine, preview with `./remove.sh --dry-run`, then run `./remove.sh`. It saves old configuration and snapshots under `~/.local/state/dotfiles/` and disables the old autosave timer and matching cron entries. Omarchy may retain its system-provided tmux package.

Codex loads global instructions from `~/.codex/AGENTS.md`, linked by `install.sh` to `shared/agents/AGENTS.md`. Put machine-local context in the gitignored `shared/agents/AGENTS.local.md`; the shared instructions ask agents to read it through `~/.agents/AGENTS.local.md`. This file must be created separately on each machine.
