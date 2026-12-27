# Ferramentas e skills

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

A tabela registra o uso declarado no Scena. O [inventário do PC](omarchy-pc.txt) também inclui pacotes antigos, drivers e dependências. O script deixa esses pacotes sob controle do sistema. A instalação normal não desinstala os itens marcados como fora de uso.

## Ferramentas compartilhadas

O [manifesto do mise](../config/shared/mise/dotfiles.toml) define Node 26, pnpm 10, Bun 1, uv 0.x e GitHub CLI 2. Claude Code, Codex, Pi, Playwright e OpenCode usam `latest`. Esses intervalos permitem versões diferentes entre instalações. O npm do Node ativo no diretório pessoal instala o Todoist CLI (`td`).

O instalador cria um link em `~/.config/mise/conf.d/dotfiles.toml`. O [mise](https://mise.jdx.dev/configuration.html) dá prioridade ao arquivo local `~/.config/mise/config.toml`. No PC, por exemplo, o Node continua em 26.8.1. Os projetos podem selecionar outra versão. O script instala apenas as ferramentas do manifesto.

No Mac, o Homebrew instala o mise. O shell carrega o nvm quando você chama `nvm`. O mise seleciona o Node por padrão. A migração preserva o nvm e os pacotes globais anteriores. Depois de abrir outro terminal, confira `mise current` e `type -a node pnpm bun uv gh td`. Pacotes npm globais pertencem à versão do Node em que foram instalados.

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

## Depois da instalação

- O script busca [Rex para Linux](https://www.superlogical.com/rex/docs/linux/installation), [Rune](https://github.com/shuv1337/rex-rune), [Scena](https://github.com/hypo-labs/scena) e [terminal-browser](https://terminal-browser.com/) se faltarem. Scena e terminal-browser também entram no Mac.
- Configure os logins do GitHub, dos agentes, do Todoist (`td auth login`) e do Tailscale.
- O script aplica os arquivos de `games/cs2/` se encontrar o diretório do jogo. Rode `./install.sh --links` depois de instalar CS2.
- Os atalhos de conversão, portas e Hydrogen usam cwebp, lsof e o CLI local da Shopify.

## Agentes

### MCP

Codex, Claude Code e OpenCode usam Context7 e Playwright nas três máquinas. O Playwright abre o Chromium sem janela e usa um perfil temporário. O Context7 funciona sem chave no PC.

O [instalador](../lib/mcp.py) lê apenas as definições de Playwright e Context7 do [TOML do Codex](../config/shared/codex/config.toml). Ele usa Python 3.11 ou superior para atualizar `~/.claude.json` e `~/.config/opencode/mcp.local.json`. Os arquivos guardam referências às variáveis. As credenciais ficam fora do Git.

Rode `./install.sh --mcp` para aplicar. O script faz backup dos arquivos que altera e migra as entradas antigas dos dotfiles para `mcp.servers` no OpenCode 2. Ele preserva configurações personalizadas. Rode `./install.sh --check-mcp` para identificar diferenças. Essa verificação confere os arquivos sem abrir uma conexão.

### Credenciais locais

Guarde as credenciais de cada máquina em `~/.config/dotfiles/secrets.env`. O arquivo fica fora do clone. Nunca envie o conteúdo ao Git, ao chat ou aos logs. Versione apenas o [modelo sem valores](../config/shared/zsh/secrets.example.env).

1. Rode `./install.sh --secrets`. O comando cria o arquivo com permissão `600` e abre o Neovim ou o vi.
2. Use uma variável por linha, no formato `NOME=valor`. Use letras maiúsculas, números e sublinhados no nome. Para configurar o Context7, remova o `# ` antes de `CONTEXT7_API_KEY=` e preencha o valor. A chave é opcional.
3. Salve com `:wq`. O instalador valida o formato sem imprimir valores. Para repetir a verificação, rode `./install.sh --check-secrets`.
4. Abra um novo terminal e reinicie os agentes. O Zsh mantém variáveis que já vieram do ambiente.

O Zsh lê os valores literalmente. Aspas e espaços depois de `=` fazem parte do valor. Não use `export`, comandos ou referências a outras variáveis.

Na primeira execução, o instalador importa atribuições simples de `~/env-vars.sh` e arquiva o original em `~/env-vars.sh.bak.dotfiles.*/`. Ele também faz isso durante a instalação, `--links` e `--mcp`. Se encontrar lógica de shell ou valores conflitantes, ele indica a linha e preserva os dois arquivos. Resolva o conflito ou mova a lógica para o arquivo de shell apropriado e repita o comando. O Zsh deixou de executar `~/env-vars.sh`.

### Instruções por máquina

O instalador gera `~/.agents/AGENTS.md` para Codex, Claude Code e OpenCode. Ele combina as camadas nesta ordem.

1. [Instruções compartilhadas](../config/shared/agents/AGENTS.md).
2. [macOS](../config/macos/agents/AGENTS.md) ou [Omarchy](../config/omarchy/agents/AGENTS.md).
3. No Omarchy, [PC](../config/omarchy/agents/pc/AGENTS.md) ou [MacBook](../config/omarchy/agents/macbook/AGENTS.md).
4. Contexto privado opcional em `~/.agents/AGENTS.local.md`.

Edite os arquivos de origem e rode `./install.sh --skills`. O arquivo gerado inclui o contexto privado. Mantenha os dois fora do Git. Se houver um arquivo local no clone antigo, o instalador salva uma cópia em `~/.local/share/dotfiles/local-backup-*/` e migra o conteúdo. Se as versões divergirem, ele para e preserva ambas.

Os agentes consultam as [regras](../config/shared/agents/rules) de Context7, acesso remoto e modelos conforme a tarefa. Confira o diff de `config/shared/codex/config.toml` antes de enviar mudanças. O Codex pode gravar estado local nesse arquivo.

### Commit e sincronização

Use `$commit-sync` no Codex CLI e `/commit-sync` no Claude Code ou OpenCode. A [skill do Codex](../config/shared/codex/skills/commit-sync/SKILL.md) lê o [mesmo comando](../config/shared/agents/commands/commit-sync.md). Ele orienta o agente a revisar as mudanças, testar, criar o commit, sincronizar a branch e confirmar o SHA remoto. O agente combina alterações compatíveis e repete os testes antes do push. Se as versões exigirem comportamentos incompatíveis, ele pausa a sincronização e pede uma decisão. A função de mesmo nome no Zsh continua separada.

### Skills

O instalador reúne as skills em `~/.agents/skills/`. O Claude Code usa a mesma pasta por `~/.claude/skills`. Os links ficam em `~/.local/share/dotfiles/agents/`. Edite as fontes abaixo ou use `/skill-manager`.

| Escopo | Diretório | Skills |
| --- | --- | --- |
| Todas | [shared](../config/shared/agents/skills) | context7-mcp, deliberate, forge, junji, yokai, review, pr-explainer, humanizer, my-voice, impeccable, scena, scena-self-host, skill-manager, writing-great-skills, rex, todoist-cli |
| macOS | [macos](../config/macos/agents/skills) | brain, feature-flow, orchestrate, handoff com o Brain |
| Omarchy | [shared](../config/omarchy/agents/skills/shared) | handoff com o arquivo `handoff.md` na raiz do projeto |
| PC | [pc](../config/omarchy/agents/skills/pc) | Nenhuma exclusiva |
| MacBook com Omarchy | [macbook](../config/omarchy/agents/skills/macbook) | Nenhuma exclusiva |
| Privadas | `~/.local/share/dotfiles/private-skills/` | Locais, fora do Git |

O instalador inclui `terminal-browser` quando encontra a skill em `~/.local/share/terminal-browser/app/skills/default/terminal-browser`.

Ao criar uma skill, o `/skill-manager` pergunta onde ela deve funcionar e usa `writing-great-skills` para escrever as instruções. Duas versões podem compartilhar o nome quando rodam em sistemas diferentes, como o `/handoff`. Se duas versões se aplicarem à mesma máquina, o instalador avisa e interrompe a montagem.

Rode `./install.sh --skills` para atualizar os links dos agentes e `./install.sh --check` para conferir todos os links. Abra uma nova sessão do agente para carregar a lista atualizada.

## Scripts

| Comando | Uso |
| --- | --- |
| pnpx | Encaminha para `pnpm dlx` quando a distribuição do pnpm não fornece o comando. |
| worktree | Gerencia worktrees, copia o ambiente e instala dependências. |
