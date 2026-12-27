![As mãos de A Criação de Adão em Braille](assets/readme/hands.svg)

# Dotfiles

Meu setup de desenvolvimento para macOS e Omarchy, com Zsh, mise, Rex e Neovim.

## Instalar

Comece com Git, Bash e Python 3. No macOS, instale as ferramentas de linha de comando do Xcode.

```sh
git clone https://github.com/vmarcosp/dotfiles ~/dotfiles
cd ~/dotfiles
./install.sh
exec zsh
```

No Omarchy, escolha `pc` ou `macbook` e inicie uma nova sessão gráfica. Para configurar [credenciais locais](docs/setup.md#credenciais-locais), rode `./install.sh --secrets`.

## Atualizar

```sh
./install.sh --update
```

Se você ainda usa o layout antigo, faça a [migração](docs/migration.md) primeiro.

![Rex Rune no Omarchy com o Codex no Second Brain à esquerda e o dashboard do Neovim à direita](assets/readme/rex.png)

[Instalação e manutenção](docs/setup.md) · [Ferramentas por sistema](docs/tools.md) · [Neovim](docs/neovim.md) · [Agentes e skills](docs/agents.md)
