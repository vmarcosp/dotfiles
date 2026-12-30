![The hands from Michelangelo's The Creation of Adam in Braille](assets/readme/hands.svg)

# <samp>dotfiles</samp>

<samp>I use the same install script on my Omarchy desktop and my VTEX MacBook running macOS.</samp>

## <samp>What I use</samp>

- <samp>Terminal · Rex on macOS, Rex with Rune on Omarchy</samp>
- <samp>Shell · Zsh, Oh My Zsh, vi mode, autosuggestions</samp>
- <samp>Editor · Neovim, ripgrep, tree-sitter</samp>
- <samp>Development · mise, Node.js, pnpm, Bun, Python, uv, Docker</samp>
- <samp>Git · GitHub CLI, Lazygit, my worktree script</samp>
- <samp>Agents · Codex, Claude Code, OpenCode, Pi</samp>
- <samp>Browser automation · Playwright, terminal-browser</samp>
- <samp>Notes and tasks · Obsidian, Todoist, td</samp>
- <samp>Access · 1Password, op, Tailscale</samp>
- <samp>macOS · Homebrew, Raycast, Rectangle, HiddenBar</samp>
- <samp>Omarchy · Hyprland, Foot, Starship, Voxtype</samp>

![Second Brain in Rex on Omarchy. Codex is on the left and my Neovim dashboard is on the right.](assets/readme/rex.png)

## <samp>Install</samp>

<samp>Start with Git, Bash and Python 3. On macOS, install the Xcode Command Line Tools first.</samp>

```sh
git clone https://github.com/vmarcosp/dotfiles ~/dotfiles
cd ~/dotfiles
./install.sh
exec zsh
```

<samp>On Omarchy, log out and back in to load the desktop layout.</samp>

<samp>On macOS, I install Rex separately. I keep [credentials](docs/setup.md#credenciais-locais) local to each machine.</samp>

```sh
./install.sh --secrets
```

## <samp>Update</samp>

<samp>Run this from the repo root.</samp>

```sh
./install.sh --update
```

<samp>Docs in Portuguese · [Setup](docs/setup.md) · [Tools by OS](docs/tools.md) · [Neovim](docs/neovim.md) · [Agents and skills](docs/agents.md)</samp>
