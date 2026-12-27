# Neovim

O alias `vim` abre o Neovim. Sem argumentos, a tela inicial mostra as mãos de *A Criação de Adão*, de Michelangelo, em Braille. O desenho se adapta à janela. Para comparar outras obras, rode `./tools/braille.sh`. Com `vim arquivo.lua`, você entra direto no arquivo.

![Dashboard do Neovim em uma janela do Rex Rune com tema claro](../assets/readme/neovim.png)

A [capa do README](../assets/readme/hands.svg) usa os mesmos pontos da [arte do dashboard](../config/shared/nvim/art/maos.txt). Veja as [obras e fontes da galeria](../tools/braille/README.md#fontes).

## Atalhos

| Tecla no modo normal | Ação |
| --- | --- |
| Ctrl+P | Procura arquivos pelo nome com Telescope. |
| Ctrl+F | Busca texto no projeto com ripgrep. |
| Ctrl+O | Alterna entre arquivos abertos. |
| Ctrl+N | Abre ou fecha a árvore na lateral. |
| Ctrl+S | Salva também nos modos de inserção e seleção. |
| Ctrl+H/J/K/L | Muda de janela. |
| J ou K | Desce ou sobe cinco linhas. Na seleção, move o bloco. |
| Ctrl+/ | Comenta a linha ou seleção. Também aceita `gcc` ou `gc` na seleção. |
| `\cl` | Limpa o destaque da busca. |
| `\gb` | Mostra ou oculta o autor da linha em arquivos do Git. |
| `\gt` | Abre o LazyGit em uma janela flutuante. |
| `\t` | Abre o terminal flutuante. |

No Telescope, digite para filtrar, pressione Enter para abrir e Esc para voltar. No terminal, use Ctrl+\\ seguido de Ctrl+N para voltar ao modo normal. Pressione `q` para fechar a janela flutuante.

O Surround edita pares de delimitadores. Por exemplo, `ysiw"` coloca a palavra atual entre aspas e `ds"` remove as aspas.

## Como funciona

O [init.lua](../config/shared/nvim/init.lua) carrega as opções, os atalhos e o tema. No Omarchy, o editor acompanha o tema do sistema. No macOS, usa Yugen por padrão e respeita a preferência anterior por Everforest claro.

O lazy.nvim carrega Telescope e nvim-tree no primeiro uso. Gitsigns, Surround e Tree-sitter entram ao abrir um arquivo. O Gitsigns mostra mudanças na margem. O Tree-sitter pula arquivos acima de 1 MiB.

O `./install.sh` instala os plugins e os parsers. A abertura normal não baixa dependências. Para abrir com os atalhos nativos de recuperação, use `DOTFILES_NVIM_MINIMAL=1 nvim`. Esse modo também funciona quando o lazy.nvim está ausente.

Para testar o perfil instalado, execute na raiz do repositório.

```sh
nvim --headless -i NONE +'luafile tests/neovim.lua' +qa!
```
