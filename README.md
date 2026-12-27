# Dotfiles

Uso o mesmo repositório no Mac com macOS, no PC com Omarchy e no MacBook com Omarchy.

[Softwares por sistema](docs/tools.md) · [Versões no mise](config/shared/mise/dotfiles.toml) · [Atalhos do Neovim](docs/neovim.md)

## Instalação do zero

Comece com o sistema instalado, Git, Bash, Python 3, acesso à internet e permissão para instalar pacotes. No macOS, instale as ferramentas de linha de comando do Xcode antes de clonar.

```sh
git clone https://github.com/vmarcosp/dotfiles ~/dotfiles
cd ~/dotfiles
./install.sh
exec zsh
```

O script detecta o sistema. No Omarchy, escolha `pc` ou `macbook` na primeira execução. O script salva a resposta em `~/.config/omarchy/machine`. Para trocar de perfil, use `OMARCHY_MACHINE=macbook ./install.sh` ou `OMARCHY_MACHINE=pc ./install.sh`. Abra uma nova sessão para aplicar o layout.

O instalador configura o shell, os links e os agentes. O mise gerencia as ferramentas de desenvolvimento nos dois sistemas. O arquivo local `~/.config/mise/config.toml` tem prioridade sobre as versões compartilhadas. No Omarchy, também configura fontes, teclado e ditado. A instalação pode pedir a senha de administrador. Veja os [pacotes e passos manuais](docs/tools.md) antes de começar.

## Credenciais locais

**Cada máquina tem seu próprio `~/.config/dotfiles/secrets.env`. Nunca faça commit desse arquivo.** O Git guarda só o [modelo sem valores](config/shared/zsh/secrets.example.env).

O instalador cria o arquivo com permissão `600`. No Mac, no PC e no MacBook com Omarchy, use o mesmo comando para editar as credenciais.

```sh
./install.sh --secrets
```

Preencha apenas as chaves usadas nessa máquina. Salve, abra um novo terminal e reinicie os agentes. Se já usa `~/env-vars.sh`, confira a [migração das variáveis](docs/tools.md#credenciais-locais). O script preserva o original em um backup local.

## Migração de uma instalação existente

Rode uma vez no macOS e em cada máquina com Omarchy. Use a mesma pasta do clone atual e mantenha o terminal aberto. A migração usa Python 3 e lê o perfil salvo no Omarchy.

```sh
git pull --ff-only
./migrate.sh --dry-run
./migrate.sh
./install.sh --check
```

Se o Git avisar sobre alterações locais, preserve os arquivos antes de continuar. Se a prévia encontrar um arquivo ou link de outra origem, confira o caminho indicado. O script para antes de trocar os links.

O script copia os arquivos locais dos agentes e recupera os rascunhos do Koi do histórico do Git. Ele salva os links anteriores e os arquivos locais em `~/.local/state/dotfiles/migrations/` ou no diretório definido por `XDG_STATE_HOME`. Para restaurar os links, use o comando `./migrate.sh --rollback` com a pasta que o script imprimiu. As cópias locais ficam no disco.

Use `./cleanup.sh --links` para arquivar apenas os links antigos, inclusive os do comando `notification`. Execute `./cleanup.sh` separadamente para retirar os pacotes e links antigos. Depois da última máquina, podemos excluir os dois scripts temporários, o teste `tests/migration.sh` e o link de transição `shared/zsh/.zshrc`.

## Atualização

Na raiz do repositório, execute um comando.

```sh
./install.sh --update
```

O script faz um fast-forward da branch atual e executa a nova versão do instalador. Se o Git encontrar um conflito, a instalação para. Para aplicar mudanças locais sem buscar commits, use `./install.sh`. O instalador não atualiza todos os pacotes do sistema.

| Comando | Efeito |
| --- | --- |
| `./install.sh --dry-run` | Mostra os links pendentes sem gravar o perfil ou instalar pacotes. |
| `./install.sh --check` | Verifica os links e retorna erro se algum divergir. |
| `./install.sh --links` | Salva o perfil e aplica os links. Pula pacotes, MCP e serviços. |
| `./install.sh --skills` | Gera as instruções e atualiza os links dos agentes e das [skills por máquina](docs/tools.md#agentes). |
| `./install.sh --secrets` | Prepara o arquivo privado e abre o editor em um terminal interativo. |
| `./install.sh --check-secrets` | Confere o formato e as permissões sem exibir valores. |
| `./install.sh --mcp` | Configura [Context7 e Playwright](docs/tools.md#mcp) sem reinstalar pacotes. |
| `./install.sh --check-mcp` | Confere as definições dos três agentes sem iniciar servidores. |
| `./install.sh --inventory` | Lista pacotes, comandos e skills locais. |
| `bash tests/bootstrap.sh` | Testa os três perfis em diretórios temporários. |

Antes de substituir um arquivo, diretório ou link, o script guarda o original em uma pasta vizinha com sufixo `.bak.dotfiles.*`. Para restaurar, confira o destino com `readlink`, remova só o link novo e mova o original de volta. O backup cobre os links. Pacotes e serviços têm estado próprio.

## Onde editar

As configurações ficam em `config/`. Cada sistema tem um `packages.sh` com a lista de pacotes e um `setup.sh` com as etapas de instalação. Os arquivos do CS2 ficam em `games/cs2/`. Guardo os papéis de parede em `assets/wallpapers/` e as imagens antigas em `assets/history/`.

- [Ferramentas e skills](docs/tools.md) documenta a stack e as dependências locais.
- [Neovim](docs/neovim.md) reúne os atalhos do editor.
- [Perfis](AGENTS.md) descreve as diferenças de hardware e os arquivos de cada máquina.
- [Links](lib/links.sh) define os destinos em `$HOME`. Edite as fontes em `config/shared/`, `config/macos/` ou `config/omarchy/`.
- [Pacotes](lib/packages.sh) usa as listas de [macOS](config/macos/packages.sh) e [Omarchy](config/omarchy/packages.sh).
- [MCP](lib/mcp.py) e [desktop](config/omarchy/desktop.sh) cuidam das configurações locais.
