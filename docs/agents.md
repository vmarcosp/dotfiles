# Agentes e skills

## Codex

Cada máquina tem seu próprio `~/.codex/config.toml`. O Codex grava ali os projetos e hooks que você autorizou. Se você definiu `CODEX_HOME`, o instalador usa esse diretório.

Na primeira instalação, o script copia [defaults.toml](../config/shared/codex/defaults.toml) com permissão `600`. Esse modelo mantém minhas opções de execução, inclusive `approval_policy = "never"` e `sandbox_mode = "danger-full-access"`. Revise essas opções antes de usar o Codex.

Edite as preferências no arquivo local. Nas próximas execuções, o instalador acrescenta os servidores MCP que faltam e preserva suas alterações.

## MCP

Codex, Claude Code e OpenCode usam Context7 e Playwright nas duas máquinas. O Playwright abre o Chromium sem janela e usa um perfil temporário. Para usar uma chave do Context7, veja [Credenciais locais](setup.md#credenciais-locais).

O [instalador](../lib/mcp.py) lê apenas as definições de Playwright e Context7 do [modelo do Codex](../config/shared/codex/defaults.toml). Ele usa Python 3.11 ou superior para atualizar `~/.claude.json` e `~/.config/opencode/mcp.local.json`. Os arquivos guardam referências às variáveis. As credenciais ficam fora do Git.

Rode `./install.sh --mcp` para aplicar. O script faz backup dos arquivos que altera e migra as entradas antigas dos dotfiles para `mcp.servers` no OpenCode 2. Ele preserva configurações personalizadas. Rode `./install.sh --check-mcp` para identificar diferenças. Essa verificação confere os arquivos sem abrir uma conexão.

## Instruções por máquina

O instalador gera `~/.agents/AGENTS.md` para Codex, Claude Code e OpenCode. Ele combina as camadas nesta ordem.

1. [Instruções compartilhadas](../config/shared/agents/AGENTS.md).
2. [macOS](../config/macos/agents/AGENTS.md) ou [Omarchy](../config/omarchy/agents/AGENTS.md).
3. Contexto privado opcional em `~/.agents/AGENTS.local.md`.

Edite os arquivos de origem e rode `./install.sh --skills`. O arquivo gerado inclui o contexto privado. Mantenha os dois fora do Git. Se houver um arquivo local no clone antigo, o instalador salva uma cópia em `~/.local/share/dotfiles/local-backup-*/` e migra o conteúdo. Se as versões divergirem, ele para e preserva ambas.

Os agentes consultam as [regras](../config/shared/agents/rules) de Context7, acesso remoto e modelos conforme a tarefa.

## Commit e sincronização

Use `$commit-sync` no Codex CLI e `/commit-sync` no Claude Code ou OpenCode. A [skill do Codex](../config/shared/codex/skills/commit-sync/SKILL.md) lê o [mesmo comando](../config/shared/agents/commands/commit-sync.md). Ele orienta o agente a revisar as mudanças, testar, criar o commit, sincronizar a branch e confirmar o SHA remoto. O agente combina alterações compatíveis e repete os testes antes do push. Se as versões exigirem comportamentos incompatíveis, ele pausa a sincronização e pede uma decisão. A função de mesmo nome no Zsh continua separada.

## Skills

O instalador reúne as skills em `~/.agents/skills/`. O Claude Code usa a mesma pasta por `~/.claude/skills`. Os links ficam em `~/.local/share/dotfiles/agents/`. Edite as fontes abaixo ou use `/skill-manager`.

| Escopo | Diretório | Skills |
| --- | --- | --- |
| Todas | [shared](../config/shared/agents/skills) | context7-mcp, deliberate, demo, explain, forge, junji, yokai, review, pr-explainer, humanizer, my-voice, impeccable, scena, skill-manager, writing-great-skills, rex, todoist-cli |
| Todas | [Scena](https://github.com/hypo-labs/scena/tree/main/.agents/skills/scena-self-host) | scena-self-host |
| macOS | [macos](../config/macos/agents/skills) | brain, feature-flow, orchestrate, handoff com o Brain |
| PC com Omarchy | [omarchy](../config/omarchy/agents/skills) | handoff com o arquivo `handoff.md` na raiz do projeto |
| Privadas | `~/.local/share/dotfiles/private-skills/` | Locais, fora do Git |

No PC, a skill `demo` guarda os vídeos em `~/Videos/demo/` e os planos em `~/Videos/demo/plans/`. O Hermes usa a mesma skill. Na mesa de revisão, selecione o MP4 pelo nome.

Use `/explain forge` para criar um vídeo técnico em inglês para o X. Nas duas máquinas, a skill salva o MP4, o código da animação e as prévias em `~/Videos/explain/<tema>/<execução>/`.

O instalador inclui `terminal-browser` quando encontra a skill em `~/.local/share/terminal-browser/app/skills/default/terminal-browser`.

Ao criar uma skill, o `/skill-manager` pergunta onde ela deve funcionar e usa `writing-great-skills` para escrever as instruções. Duas versões podem compartilhar o nome quando rodam em sistemas diferentes, como o `/handoff`. Se duas versões se aplicarem à mesma máquina, o instalador avisa e interrompe a montagem.

Rode `./install.sh --skills` para atualizar os links dos agentes e `./install.sh --check` para conferir todos os links. Abra uma nova sessão do agente para carregar a lista atualizada.

### Atualizar `scena-self-host`

O Scena mantém a skill em `.agents/skills/scena-self-host`. O caminho `skills/scena-self-host` aponta para a mesma pasta. Faça as alterações no Scena, inclusive as do verbo `theme`.

O Dotfiles fixa o commit e o hash da pasta em [`.skill-lock.json`](../config/shared/agents/.skill-lock.json). Na primeira instalação de cada revisão, `./install.sh --skills` usa Git para baixar a skill em `~/.local/share/dotfiles/scena-skills/<commit>/`. O bootstrap completo e `--links` fazem o mesmo. As próximas execuções verificam o cache local. Se a busca falhar, o instalador preserva o link anterior.

Depois do merge no Scena, confira se a revisão publicada em `main` contém a mudança. Na raiz do Dotfiles, fixe essa revisão e confira o diff antes de atualizar os links.

```sh
SCENA_COMMIT=$(git ls-remote https://github.com/hypo-labs/scena.git refs/heads/main | cut -f1)
python3 lib/scena_skill.py --pin "$SCENA_COMMIT"
git diff -- config/shared/agents/.skill-lock.json
./install.sh --skills
./install.sh --check
```

Confira o conteúdo em `~/.agents/skills/scena-self-host/` e faça o commit da mudança do lock no Dotfiles. Para voltar à revisão anterior, repita o processo com o SHA anterior. A skill `scena` tem uma entrada separada.
