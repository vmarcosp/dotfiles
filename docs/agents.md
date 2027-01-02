# Agentes e skills

## Do pedido à revisão

Quando peço “corrija meu site”, o Orchestrator consulta o mapa em `~/Work/orchestrator/AGENTS.md`. Ele confere o diretório e o UUID da conversa do Lead de Site. A skill local `orchestrator` escolhe o fluxo e acompanha a entrega.

Para ativar um [Lead](../config/shared/agents/rules/lead.md), envie esta instrução na conversa do projeto. Substitua o nome e o diretório.

> Leia ~/.agents/rules/lead.md e assuma o papel de Lead de Site em ~/Work/marcos.id nesta conversa.

O papel vale só nessa conversa. Repita a instrução ao abrir um novo chat. O Lead decide quando compactar e quando trocar de conversa. Se precisar retomar trabalho, use `/handoff write` antes e `/handoff read` na volta.

Cada projeto tem um Lead principal no checkout canônico, de preferência em `main`. Nunca troque de branch automaticamente se houver alterações locais. Reutilize o Lead principal se ele estiver livre ou se o pedido tiver relação com o trabalho em curso. O Forge continua em um worktree separado, com um único responsável pela escrita.

Antes de cada tarefa, rode `git fetch origin` e confira a branch padrão do remoto. Use o SHA de `origin/<branch padrão>` ou de uma dependência combinada. Só atualize o checkout principal com `git merge --ff-only` se ele estiver livre, limpo e na branch padrão. Se houver divergência, alterações locais ou outra branch ativa, preserve o checkout e avise o Orchestrator.

Crie todos os worktrees de desenvolvimento em `~/.worktrees`. Por exemplo, em Dotfiles, `worktree --base origin/main feat/menu` cria `~/.worktrees/dotfiles-wt-feat-menu`, mesmo a partir de outro worktree. O comando busca a branch remota indicada. Sem `--base`, uma branch nova parte da branch padrão atual do remoto. Para usar um commit específico, passe o SHA em `--base`. Combine qualquer mudança de caminho antes de mover um worktree. Preserve os de deploy e os que ainda estão em uso.

Se o Lead estiver ocupado, avalie se a nova tarefa é independente e se vale separá-la. Só nesse caso o Orchestrator designa um Lead temporário em outra aba da mesma sessão Rex. O Lead temporário recebe um worktree e uma branch exclusivos, com a referência e o SHA da base. O Orchestrator registra os Leads ativos, as dependências e o responsável pela integração no handoff. Ao concluir a tarefa, o Lead temporário libera a vaga e preserva a branch e o worktree.

Entre sessões do Codex, use `codex queue --thread "$uuid" --message "$message"` diretamente com o Orchestrator e os Leads envolvidos. Antes de editar, informe UUID, worktree, branch, base, escopo, arquivos e dependências. Avise quando abrir o PR ou mudar o escopo. Se duas tarefas alteram o mesmo arquivo ou compartilham um contrato, combinem antes quem faz a mudança ou qual tarefa vem primeiro.

Um único Lead por vez cuida da integração, de preferência o Lead principal. Se ele estiver ocupado, o Orchestrator coordena a integração. Só faça merge com autorização e depois de conferir a base, o HEAD revisado e os checks. Após cada merge, rode `git fetch origin` e informe o novo SHA da base aos demais Leads e ao Orchestrator. Cada Lead incorpora a base nos próprios PRs e repete os checks, sem force push. Aguarde essa validação antes de integrar o próximo PR.

O Orchestrator mantém o painel geral em pt-BR. Cada Lead informa o que mudou nas suas tarefas. Use uma linha por tarefa, com projeto, PR ou entrega, responsável e estado.

```text
[...] Dotfiles · Regra do painel · Lead Dotfiles · Validando a documentação
[x] Site · Página inicial · Lead de Site · Aguardando revisão
```

Use `[...]` para andamento, `[x]` para aguardando, `[?]` para decisão ou bloqueio, `[✓]` para concluído e `[--]` para cancelado.

Mostre o painel ao iniciar uma demanda independente, quando algo relevante mudar, em caso de bloqueio e na entrega. Durante a coordenação ativa, faça um resumo a cada 4–5 atualizações substantivas ou 10–15 minutos. Evite repetir avisos idênticos. Só acrescente tópicos se ajudarem a entender mudanças, próximos passos ou decisões.

Se eu pedir um resumo em uma linha, mantenha os marcadores e separe os itens com ` | `, sem título nem lista.

O Rex continua responsável por comandos, gestão e inspeção das sessões. Só envie mensagens pelo Rex quando faltar um canal nativo.

Nas conversas atuais, peça a cada Lead que releia a regra e informe o projeto e o valor de `$CODEX_THREAD_ID`. Inclua o UUID do Orchestrator no primeiro contato. Após `/clear`, anuncie o novo UUID aos envolvidos. Com `/compact`, a conversa continua. Se estiver aguardando apenas a resposta, encerre o turno para o Codex processar a fila.

As skills também funcionam fora do Rex. Para delegar, siga a [regra de modelos](../config/shared/agents/rules/models.md). O Yokai permite escolher o agente e o modelo de uma execução isolada ou por fase do Junji. Use Git para comparar revisões e `gh` para conferir o SHA e os checks do PR.

- Use [research](../config/shared/agents/skills/research/SKILL.md) para conferir uma fonte (`quick`), comparar alternativas (`standard`) ou investigar em paralelo (`deep`). Para SDKs e APIs, consulte o Context7.
- O Forge usa a revisão do projeto ou [review](../config/shared/agents/skills/review/SKILL.md). O preset `heavy` inclui [QA](../config/shared/agents/skills/qa/SKILL.md). Nos demais, use `qa=medium` para incluir essa etapa. No Junji, os critérios entram no plano e os checks acompanham as fases.
- Para inspecionar uma página ao lado do terminal, use o Terminal Browser. Para testar a interação, use o Playwright. No Scena, `scena-qa` e `scena-video` complementam o QA.
- Para lembretes pessoais, use o Todoist com `/todoist-cli`.

## Gravação e evidência

Se o projeto já gravou o fluxo, reutilize o vídeo. Caso contrário, execute o [cenário de QA](../config/shared/agents/skills/demo/EVIDENCE.md) com o gravador da demo. Defina `QA_SHA` com o SHA da versão em teste e use um diretório novo por execução.

```sh
dir=$(mktemp -d)
~/.agents/skills/demo/scripts/record evidence flow.mjs "$dir/resultado.mp4"
```

O Playwright grava o WebM original. O FFmpeg gera o MP4. O JSONL registra os eventos e o resultado do cenário. Confira a gravação e associe cada resultado ao SHA e ao viewport testados. Para vídeos comerciais, use `/demo`.

Siga o padrão de artefatos do Scena e reúna as gravações em uma página de revisão. Anexe ao PR evidências que os revisores consigam abrir, mesmo sem acesso à página privada.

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

## Skills

Para instalar só uma skill fora dos dotfiles, veja os [comandos e requisitos de distribuição pública](skills-distribution.md).

O instalador reúne as skills em `~/.agents/skills/`. O Claude Code usa a mesma pasta por `~/.claude/skills`. Os links ficam em `~/.local/share/dotfiles/agents/`. Edite as fontes abaixo ou use `/skill-manager`.

| Escopo | Diretório | Skills |
| --- | --- | --- |
| Todas | [shared](../config/shared/agents/skills) | context7-mcp, deliberate, demo, explain, forge, junji, yokai, qa, research, review, pr-explainer, impeccable, scena, scena-self-host, taste-lume, skill-manager, writing-great-skills, rex, todoist-cli |
| macOS | [macos](../config/macos/agents/skills) | brain, feature-flow, orchestrate, handoff com o Brain |
| PC com Omarchy | [omarchy](../config/omarchy/agents/skills) | handoff com o arquivo `handoff.md` na raiz do projeto |
| Privadas | `~/.local/share/dotfiles/private-skills/` | Locais, fora do Git |

Use [taste-lume](../config/shared/agents/skills/taste-lume/SKILL.md) para aplicar a identidade visual de marcos.id em novos artefatos do Scena.

No PC, a skill `demo` guarda os vídeos em `~/Videos/demo/` e os planos em `~/Videos/demo/plans/`. O Hermes usa a mesma skill. Na mesa de revisão, selecione o MP4 pelo nome.

Use `/explain forge` para criar um vídeo técnico em inglês para o X. Nas duas máquinas, a skill salva o MP4, o código da animação e as prévias em `~/Videos/explain/<tema>/<execução>/`.

O instalador inclui `terminal-browser` quando encontra a skill em `~/.local/share/terminal-browser/app/skills/default/terminal-browser`.

Ao criar uma skill, o `/skill-manager` pergunta onde ela deve funcionar e usa `writing-great-skills` para escrever as instruções. Duas versões podem compartilhar o nome quando rodam em sistemas diferentes, como o `/handoff`. Se duas versões se aplicarem à mesma máquina, o instalador avisa e interrompe a montagem.

Rode `./install.sh --skills` para atualizar os links dos agentes e `./install.sh --check` para conferir todos os links. Abra uma nova sessão do agente para carregar a lista atualizada.
