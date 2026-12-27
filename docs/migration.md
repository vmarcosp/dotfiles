# Migração do layout antigo

Use este guia se o clone ainda tem as configurações em `shared/`, `macos/` e `omarchy/` na raiz. Se os links já apontam para `config/`, siga a [atualização normal](setup.md#atualização).

Use a mesma pasta do clone atual e mantenha o terminal aberto. A migração usa Python 3 e lê o perfil salvo no Omarchy.

```sh
git pull --ff-only && ./migrate.sh --dry-run
```

Confira a prévia. Se todos os caminhos estiverem corretos, aplique a migração.

```sh
./migrate.sh && ./install.sh --check
```

Se o Git avisar sobre alterações locais, preserve os arquivos antes de continuar. Se a prévia encontrar um arquivo ou link de outra origem, confira o caminho indicado. O script para antes de trocar os links.

O script copia os arquivos locais dos agentes e recupera os rascunhos do Koi do histórico do Git. Ele salva os links anteriores e os arquivos locais em `~/.local/state/dotfiles/migrations/` ou no diretório definido por `XDG_STATE_HOME`. Para restaurar os links, use o comando `./migrate.sh --rollback` com a pasta que o script imprimiu. As cópias locais ficam no disco.

Use `./cleanup.sh --links` para arquivar apenas os links antigos, inclusive os do comando `notification`. Para remover também os pacotes antigos, confira a lista com `./cleanup.sh --dry-run` antes de executar `./cleanup.sh`. Depois da última máquina, podemos excluir os dois scripts temporários, o teste `tests/migration.sh` e o link de transição `shared/zsh/.zshrc`.
