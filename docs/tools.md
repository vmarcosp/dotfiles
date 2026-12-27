# Ferramentas por sistema

Veja também [Agentes e skills](agents.md) e [Neovim](neovim.md).

O [inventário do PC](omarchy-pc.txt) registra os pacotes explícitos na data da revisão. Rode `./install.sh --inventory` em cada máquina para conferir as versões atuais. O inventário inclui ferramentas fora da instalação padrão. Revise os caminhos locais antes de compartilhar a saída.

## O que cada máquina recebe

| Grupo | macOS | Omarchy PC | Omarchy MacBook |
| --- | --- | --- | --- |
| Pacotes do sistema | Homebrew | Omarchy e AUR | Omarchy e AUR |
| Desenvolvimento | mise | mise | mise |
| Terminal e editor | Rex e Neovim | Rex, Rune, Foot e Neovim | Rex, Rune, Foot, Neovim e tmux |
| Navegador | Arc, Chrome e Safari | Chrome e Chromium | Chrome e Chromium |
| Tarefas e notas | Todoist, td e Obsidian | Todoist, td e Obsidian | Todoist, td e Obsidian |
| Comunicação | Discord | Discord web e Hermes Desktop | Discord web e Hermes Desktop |
| Desktop | Raycast, Rectangle e HiddenBar | Hyprland e qBittorrent | Hyprland e qBittorrent |
| Mídia | Moonlight e Spotify | Moonlight, Spotify e Jellyfin | Moonlight, Spotify, Jellyfin e OBS Studio |
| Jogos | Moonlight | Steam | Steam e RetroArch |
| Voz e rede | Tailscale | Voxtype e Tailscale | Voxtype e Tailscale |
| Senhas | 1Password e op | 1Password e op | 1Password e op |

A tabela registra o uso declarado no Scena. O [inventário do PC](omarchy-pc.txt) também inclui drivers e ferramentas que instalei à parte. O script deixa esses pacotes sob controle do sistema. A instalação normal não desinstala os itens marcados como fora de uso.

## Ferramentas compartilhadas

O [manifesto do mise](../config/shared/mise/dotfiles.toml) define Node 26, pnpm 10, Bun 1, uv 0.x e GitHub CLI 2. Claude Code, Codex, Pi, Playwright e OpenCode usam `latest`. Esses intervalos permitem versões diferentes entre instalações. O npm do Node ativo no diretório pessoal instala o Todoist CLI (`td`).

O instalador cria um link em `~/.config/mise/conf.d/dotfiles.toml`. O [mise](https://mise.jdx.dev/configuration.html) dá prioridade ao arquivo local `~/.config/mise/config.toml`. No PC, o arquivo local fixa Node 26.8.1 e OpenCode 2.0.32. O mise usa a instalação existente em `~/.opencode/bin`. Os projetos podem selecionar outra versão. O script instala apenas as ferramentas do manifesto.

No Mac, o Homebrew instala o mise. O shell carrega o nvm quando você chama `nvm`. O mise seleciona o Node por padrão. A migração preserva o nvm e os pacotes globais anteriores. Depois de abrir outro terminal, confira `mise current` e `type -a node pnpm bun uv gh td`. Pacotes npm globais pertencem à versão do Node em que foram instalados.

Para conferir uma migração, abra um novo terminal e rode `./install.sh --inventory` na raiz do clone. A seção `Commands on PATH` mostra quais executáveis o shell encontra. A seção `Active mise tools at HOME` mostra a versão de cada ferramenta e o arquivo que a selecionou. A lista de versões instaladas vem logo depois.

No Mac, compare os pacotes globais do npm ativo com os de cada versão em `$NVM_DIR/versions/node` ou `~/.nvm/versions/node`. Se o Node do mise usar outro prefixo, ele também aparece na saída. O inventário lê as pastas com o npm atual. Ele mantém o nvm e os pacotes antigos intactos.

Git, zsh, Oh My Zsh, vi-mode e zsh-autosuggestions compõem o shell. Neovim usa ripgrep na busca. Koi mantém o CLI, Yokai e as skills junji e yokai na mesma versão.

## macOS

A [lista do Homebrew](../config/macos/packages.sh) inclui Docker Desktop, container, Google Cloud CLI, wget, curl, jq, LazyGit, Python, GnuPG, WebP e as fontes JetBrains Mono e Symbols Only Nerd Font. O sistema fornece Safari, SSH e lsof.

Instale Rex para Mac separadamente. O Homebrew desativou [Arc](https://formulae.brew.sh/cask/arc) e [pidof](https://formulae.brew.sh/formula/pidof). O script preserva as cópias locais e avisa se faltarem.

## Omarchy

A [lista do Omarchy](../config/omarchy/packages.sh) separa pacotes comuns, AUR e extras do MacBook. O [manifesto do Omarchy](../config/omarchy/mise/omarchy.toml) instala flyctl.

- Terminal e desktop. eza, zoxide, fzf, fd, bat, btop, fastfetch, tldr, dua, Starship, wl-clipboard, fcitx5 e fontes Space Mono, Inter e IBM Plex.
- Desenvolvimento. Docker, Compose, Buildx, LazyDocker, Python, Clang, Ruby, Lua, LuaRocks, tree-sitter-cli, GnuPG, OpenSSH e UFW.
- Documentos e arquivos. LibreOffice, Evince, Xournal++, Nautilus e LocalSend.
- Mídia. GPU Screen Recorder, Kdenlive, ImageMagick, Pinta, imv, mpv, yt-dlp, Sunshine, Bazarr, Sonarr, Radarr e Prowlarr. Configure os serviços separadamente.
- Ditado em português. Voxtype e wtype.
- O [início da sessão](../config/omarchy/hypr/autostart.lua) abre Rune no workspace 2. O Foot atende aos comandos de terminal do desktop. O PC abre Discord web. Crie o atalho `Discord.desktop` no Chrome.

### Conferir o login

Assim que os aplicativos abrirem, rode `./install.sh --inventory`. A seção `Login workspaces` usa a mesma [lista de aplicativos](../config/omarchy/hypr/login.lua) do Hyprland. A coluna `expected` indica o workspace de login. O campo `now` mostra onde as janelas estão naquele momento.

- `launcher missing` indica que o arquivo `.desktop` não apareceu nos diretórios de aplicativos.
- `no matching window` indica que nenhuma janela aberta tem a classe inicial esperada. Confira se o aplicativo abriu e se a classe mudou.
- `session unavailable` indica que o inventário não conseguiu consultar o Hyprland.

O comando não abre nem move janelas. As regras de login duram 30 segundos. Se você mover uma janela depois, o inventário mostra o novo workspace.

## Depois da instalação

- O script busca [Rex para Linux](https://www.superlogical.com/rex/docs/linux/installation), [Rune](https://github.com/shuv1337/rex-rune), [Scena](https://github.com/hypo-labs/scena) e [terminal-browser](https://terminal-browser.com/) se faltarem. Scena e terminal-browser também entram no Mac.
- Configure os logins do GitHub, dos agentes, do Todoist (`td auth login`) e do Tailscale.
- O script aplica os arquivos de `games/cs2/` se encontrar o diretório do jogo. Rode `./install.sh --links` depois de instalar CS2.
- Os atalhos de conversão, portas e Hydrogen usam cwebp, lsof e o CLI local da Shopify.

## Scripts

| Comando | Uso |
| --- | --- |
| pnpx | Encaminha para `pnpm dlx` quando a distribuição do pnpm não fornece o comando. |
| worktree | Gerencia worktrees, copia o ambiente e instala dependências. |
