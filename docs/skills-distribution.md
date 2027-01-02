# Distribuição de skills

Use Node.js e npm para executar os comandos em um projeto limpo. Para instalação global, acrescente `-g`. Cada URL seleciona uma pasta com seu próprio `SKILL.md` e arquivos auxiliares. A listagem da raiz sem selecionar uma skill pode omitir os diretórios em `config/`.

## Catálogo atual

Os seis itens também aceitam o comando curto `npx skills add vmarcosp/dotfiles --skill <slug>`. Use o slug específico da tabela.

| Slug | Instalação | Requisitos de execução |
| --- | --- | --- |
| [deliberate](https://github.com/vmarcosp/dotfiles/blob/main/config/shared/agents/skills/deliberate/SKILL.md) | `npx skills add https://github.com/vmarcosp/dotfiles/tree/main/config/shared/agents/skills/deliberate --skill deliberate` | Agentes independentes; Yokai opcional. |
| [demo](https://github.com/vmarcosp/dotfiles/blob/main/config/shared/agents/skills/demo/SKILL.md) | `npx skills add https://github.com/vmarcosp/dotfiles/tree/main/config/shared/agents/skills/demo --skill demo` | Bash, Node.js 20+, npm, Chromium, FFmpeg (libx264) e ffprobe. |
| [forge](https://github.com/vmarcosp/dotfiles/blob/main/config/shared/agents/skills/forge/SKILL.md) | `npx skills add https://github.com/vmarcosp/dotfiles/tree/main/config/shared/agents/skills/forge --skill forge` | Git, GitHub CLI autenticado, agentes independentes e checks do projeto. Review e QA opcionais como skills. |
| [notification](https://github.com/vmarcosp/dotfiles/blob/main/skills/notification/SKILL.md) | `npx skills add https://github.com/vmarcosp/dotfiles/tree/main/skills/notification --skill notification` | Bash; macOS com osascript ou Linux com omarchy-notification-send/notify-send. Fallback no terminal. |
| [orchestrate](https://github.com/vmarcosp/dotfiles/blob/main/config/macos/agents/skills/orchestrate/SKILL.md) | `npx skills add https://github.com/vmarcosp/dotfiles/tree/main/config/macos/agents/skills/orchestrate --skill orchestrate` | Bash, Git, Koi com Junji/Yokai, backend configurado e agentes independentes. Rex opcional. Brain/Jira conforme o projeto. |
| [pr-explainer](https://github.com/vmarcosp/dotfiles/blob/main/config/shared/agents/skills/pr-explainer/SKILL.md) | `npx skills add https://github.com/vmarcosp/dotfiles/tree/main/config/shared/agents/skills/pr-explainer --skill pr-explainer` | Acesso ao diff e código; Git e gh quando o PR está no GitHub. |

Notification é um pacote opcional em `skills/notification`. A instalação de Dotfiles continua sem instalar Notification automaticamente.

## Outras skills autorais

| Slug ou variante | Instalação | Requisitos de execução |
| --- | --- | --- |
| [explain](https://github.com/vmarcosp/dotfiles/blob/main/config/shared/agents/skills/explain/SKILL.md) | `npx skills add https://github.com/vmarcosp/dotfiles/tree/main/config/shared/agents/skills/explain --skill explain` | Bash, Node.js 20+, npm, Chromium, FFmpeg (libx264) e ffprobe. |
| [qa](https://github.com/vmarcosp/dotfiles/blob/main/config/shared/agents/skills/qa/SKILL.md) | `npx skills add https://github.com/vmarcosp/dotfiles/tree/main/config/shared/agents/skills/qa --skill qa` | Checks e ambiente de teste do projeto. Demo e Scena opcionais para evidência/revisão. |
| [research](https://github.com/vmarcosp/dotfiles/blob/main/config/shared/agents/skills/research/SKILL.md) | `npx skills add https://github.com/vmarcosp/dotfiles/tree/main/config/shared/agents/skills/research --skill research` | Fontes primárias; Context7 e agentes independentes conforme escopo. |
| [review](https://github.com/vmarcosp/dotfiles/blob/main/config/shared/agents/skills/review/SKILL.md) | `npx skills add https://github.com/vmarcosp/dotfiles/tree/main/config/shared/agents/skills/review --skill review` | Acesso ao diff, requisitos e checks do projeto. |
| [taste-lume](https://github.com/vmarcosp/dotfiles/blob/main/config/shared/agents/skills/taste-lume/SKILL.md) | `npx skills add https://github.com/vmarcosp/dotfiles/tree/main/config/shared/agents/skills/taste-lume --skill taste-lume` | Python 3 para compor HTML offline; Scena e acesso autorizado para publicação. |
| [skill-manager](https://github.com/vmarcosp/dotfiles/blob/main/config/shared/agents/skills/skill-manager/SKILL.md) | `npx skills add https://github.com/vmarcosp/dotfiles/tree/main/config/shared/agents/skills/skill-manager --skill skill-manager` | Checkout de Dotfiles, Bash e instalador local. |
| [brain](https://github.com/vmarcosp/dotfiles/blob/main/config/macos/agents/skills/brain/SKILL.md) | `npx skills add https://github.com/vmarcosp/dotfiles/tree/main/config/macos/agents/skills/brain --skill brain` | Vault privado configurado e regras locais autorizadas. A instalação não fornece notas nem credenciais. |
| [feature-flow](https://github.com/vmarcosp/dotfiles/blob/main/config/macos/agents/skills/feature-flow/SKILL.md) | `npx skills add https://github.com/vmarcosp/dotfiles/tree/main/config/macos/agents/skills/feature-flow --skill feature-flow` | Brain, Jira, regras e skills de RFC/PR do projeto; agentes independentes. |
| [handoff-macos](https://github.com/vmarcosp/dotfiles/blob/main/config/macos/agents/skills/handoff/SKILL.md) | `npx skills add https://github.com/vmarcosp/dotfiles/tree/main/config/macos/agents/skills/handoff --skill handoff` | Vault Brain configurado; instala o nome handoff. |
| [handoff-omarchy](https://github.com/vmarcosp/dotfiles/blob/main/config/omarchy/agents/skills/handoff/SKILL.md) | `npx skills add https://github.com/vmarcosp/dotfiles/tree/main/config/omarchy/agents/skills/handoff --skill handoff` | Raiz de projeto ou worktree Git; instala o nome handoff. |

Instale somente uma variante de `handoff` por projeto. Ambas têm o mesmo nome de skill. As variantes Brain e Feature Flow seguem a configuração privada do usuário e do projeto.

## Origem e escopo

- Deliberate e Forge evoluíram de second-opinion e pr-loop em `97397fe`. Orchestrate, Brain e Handoff foram introduzidos em `25ec8e5`. Feature Flow foi introduzido em `cadd5b7`. Notification é uma distribuição independente dos arquivos históricos retirados do bootstrap em `d3ee9e8`.
- Demo e Explain foram adicionados em `f270186`. PR Explainer e Review identificam Marcos Oliveira como autor. QA e Research foram adicionados em `86d59df`. Taste Lume foi adicionado em `abbd3e3`; as fontes incluídas mantêm suas licenças.
- Skills do produto Scena têm origem canônica no repositório público [hypo-labs/scena](https://github.com/hypo-labs/scena). Use `npx skills add https://github.com/hypo-labs/scena/tree/main/.agents/skills/scena --skill scena` e `npx skills add https://github.com/hypo-labs/scena/tree/main/.agents/skills/scena-self-host --skill scena-self-host`. As cópias locais de Dotfiles mantêm preferências pessoais.
- Junji e Yokai pertencem ao Koi; instale pelo [projeto Koi](https://github.com/getkoi/koi). Impeccable usa o [upstream](https://github.com/pbakaus/impeccable). Rex fornece seu stub pelo próprio CLI. Todoist CLI é de Doist. Writing Great Skills vem de [mattpocock/skills](https://github.com/mattpocock/skills). Não fazem parte da distribuição autoral de Dotfiles.
- A origem autoral do wrapper context7-mcp não está confirmada. my-voice, humanizer e commit-sync foram retiradas e não fazem parte do catálogo.

## Verificação

Rode `python3 tests/skills-distribution.py` no checkout a publicar. O teste instala cada pacote autoral em um projeto limpo, compara seus arquivos e verifica a preservação de permissões executáveis. Depois de publicar em main, rode `python3 tests/skills-distribution.py --remote` para verificar as URLs públicas contra a mesma revisão local. Use `--catalog-root` para testar os seis comandos curtos a partir da raiz, com ou sem `--remote`.
