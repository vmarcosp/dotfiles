# Validação em hardware

## Próximo login

- **Omarchy PC** — Antes de mover as janelas, rode `./install.sh --inventory`. Confira Hermes no workspace 5 e Spotify no 9.
- **Omarchy MacBook** — Confira Rune no workspace 2 e Obsidian no 4. Registre os pacotes explícitos com `pacman -Qe` e revise a lista antes de versioná-la.
- **macOS** — Abra um novo terminal e rode `./install.sh --inventory`. Confira os caminhos ativos e compare os globais npm do mise com os de cada versão do nvm.

Veja [como ler o inventário](tools.md) e [como conferir o login](tools.md#conferir-o-login).

## Migração do Codex

O PC já usa um arquivo privado. No Mac e no MacBook com Omarchy, rode `./install.sh --update` e confira `./install.sh --check` e `./install.sh --check-mcp`. Depois que as três máquinas usarem arquivos locais, remova o antigo `config/shared/codex/config.toml`. Veja o [guia do Codex](agents.md#codex).

## Conferido no PC em 27/12/2026

Os seis atalhos de login existem. O Hyprland recarregou sem erros. Mantive os ajustes locais de Node 26.8.1 e OpenCode 2.0.32. O [inventário do PC](omarchy-pc.txt) já reflete a limpeza de pacotes.
