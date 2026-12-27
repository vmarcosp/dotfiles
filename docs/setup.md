# Instalação e manutenção

Comece pelo [README](../README.md) para instalar do zero. Se você usa o layout antigo, siga o [guia de migração](migration.md).

## Primeira execução

Tenha acesso à internet e permissão para instalar pacotes. O instalador configura o shell, o mise, o Neovim e os agentes. Ele também cria os links em `$HOME`.

- **macOS** — Instale as ferramentas de linha de comando do Xcode antes de clonar. O script instala o Homebrew se faltar. Instale o Rex separadamente.
- **Omarchy** — Escolha `pc` ou `macbook` na primeira execução. O instalador salva o perfil em `~/.config/omarchy/machine` e configura teclado, fontes e ditado. Para trocar, rode `OMARCHY_MACHINE=macbook ./install.sh` ou `OMARCHY_MACHINE=pc ./install.sh`. Inicie uma nova sessão gráfica para aplicar o layout.

Confira os [logins e os passos manuais](tools.md#depois-da-instalação). O [manifesto compartilhado](../config/shared/mise/dotfiles.toml) define as versões das ferramentas gerenciadas pelo mise. Os ajustes locais em `~/.config/mise/config.toml` têm prioridade.

## Credenciais locais

Guarde as credenciais de cada máquina em `~/.config/dotfiles/secrets.env`. O arquivo fica fora do clone. Nunca envie o conteúdo ao Git, ao chat ou aos logs. Versione apenas o [modelo sem valores](../config/shared/zsh/secrets.example.env).

1. Rode `./install.sh --secrets`. O comando cria o arquivo com permissão `600` e abre o Neovim ou o vi.
2. Use uma variável por linha, no formato `NOME=valor`. Use letras maiúsculas, números e sublinhados no nome. Para configurar o Context7, remova o `# ` antes de `CONTEXT7_API_KEY=` e preencha o valor. A chave é opcional.
3. Salve com `:wq`. O instalador valida o formato sem imprimir valores. Para repetir a verificação, rode `./install.sh --check-secrets`.
4. Abra um novo terminal e reinicie os agentes. O Zsh mantém variáveis que já vieram do ambiente.

O Zsh lê os valores literalmente. Aspas e espaços depois de `=` fazem parte do valor. Não use `export`, comandos ou referências a outras variáveis.

Na primeira execução, o instalador importa atribuições simples de `~/env-vars.sh` e arquiva o original em `~/env-vars.sh.bak.dotfiles.*/`. Ele também faz isso durante a instalação, `--links` e `--mcp`. Se encontrar lógica de shell ou valores conflitantes, ele indica a linha e preserva os dois arquivos. Resolva o conflito ou mova a lógica para o arquivo de shell apropriado e repita o comando. O Zsh deixou de executar `~/env-vars.sh`.

## Atualização

Na raiz do repositório, execute um comando.

```sh
./install.sh --update
```

O script faz um fast-forward da branch atual e executa a nova versão do instalador. Se o Git encontrar um conflito, a instalação para. Para aplicar mudanças locais sem buscar commits, use `./install.sh`. O instalador não atualiza todos os pacotes do sistema.

| Comando | Efeito |
| --- | --- |
| `./install.sh --dry-run` | Mostra os links pendentes sem gravar o perfil ou instalar pacotes. |
| `./install.sh --check` | Confere os links e a presença do arquivo local do Codex. |
| `./install.sh --links` | Salva o perfil, prepara o [arquivo local do Codex](agents.md#codex) e aplica os links. Pula pacotes, MCP e serviços. |
| `./install.sh --skills` | Gera as instruções e atualiza os links dos agentes e das [skills por máquina](agents.md#skills). |
| `./install.sh --secrets` | Prepara o arquivo privado e abre o editor em um terminal interativo. |
| `./install.sh --check-secrets` | Confere o formato e as permissões sem exibir valores. |
| `./install.sh --mcp` | Configura [Context7 e Playwright](agents.md#mcp) sem reinstalar pacotes. |
| `./install.sh --check-mcp` | Confere as definições dos três agentes sem iniciar servidores. |
| `./install.sh --inventory` | Lista pacotes, comandos e skills locais. |
| `bash tests/bootstrap.sh` | Testa os três perfis em diretórios temporários. |

Antes de substituir um arquivo, diretório ou link, o script guarda o original em uma pasta vizinha com sufixo `.bak.dotfiles.*`. Para restaurar, confira o destino com `readlink`, remova só o link novo e mova o original de volta. Restaurar os arquivos não reverte alterações em pacotes ou serviços.

## Onde editar

As configurações ficam em `config/`. Cada sistema tem um `packages.sh` com a lista de pacotes e um `setup.sh` com as etapas de instalação. Os arquivos do CS2 ficam em `games/cs2/`. Guardo os papéis de parede em `assets/wallpapers/` e as imagens antigas em `assets/history/`.

- O guia [Ferramentas por sistema](tools.md) lista os pacotes e as dependências locais.
- O guia [Agentes e skills](agents.md) descreve os MCPs, as instruções e os comandos.
- [Neovim](neovim.md) reúne os atalhos do editor.
- O guia de [perfis](../AGENTS.md) descreve as diferenças de hardware e os arquivos de cada máquina.
- O [script de links](../lib/links.sh) define os destinos em `$HOME`. Edite as fontes em `config/shared/`, `config/macos/` ou `config/omarchy/`.
- O [instalador de pacotes](../lib/packages.sh) usa as listas de [macOS](../config/macos/packages.sh) e [Omarchy](../config/omarchy/packages.sh).
- [MCP](../lib/mcp.py) e [desktop](../config/omarchy/desktop.sh) cuidam das configurações locais.
