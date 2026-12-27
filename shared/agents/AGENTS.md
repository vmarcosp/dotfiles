<!-- context7 -->
Use Context7 MCP to fetch current documentation whenever the user asks about a library, framework, SDK, API, CLI tool, or cloud service -- even well-known ones like React, Next.js, Prisma, Express, Tailwind, Django, or Spring Boot. This includes API syntax, configuration, version migration, library-specific debugging, setup instructions, and CLI tool usage. Use even when you think you know the answer -- your training data may not reflect recent changes. Prefer this over web search for library docs.

Do not use for: refactoring, writing scripts from scratch, debugging business logic, code review, or general programming concepts.

## Steps

1. Always start with `resolve-library-id` using the library name and the user's question, unless the user provides an exact library ID in `/org/project` format
2. Pick the best match (ID format: `/org/project`) by: exact name match, description relevance, code snippet count, source reputation (High/Medium preferred), and benchmark score (higher is better). If results don't look right, try alternate names or queries (e.g., "next.js" not "nextjs", or rephrase the question). Use version-specific IDs when the user mentions a version
3. `query-docs` with the selected library ID and the user's full question (not single words)
4. Answer using the fetched docs
<!-- context7 -->

## Chat

When talking to me in chat, follow ASD-STE100 (Simplified Technical English) principles:

1. Write short sentences (max 15-20 words).
2. Eliminate filler words, conversational introductory fluff, and hedging ("it is important to note").
3. Use active voice and simple present tense.
4. Use precise, standard technical vocabulary without unnecessary jargon.
5. Provide the direct answer first.

Also:

- Use bullets to organize long explanations.
- Add ASCII diagrams when they clarify structure, flow, or relationships.

## Writing

For prose the user will send or ship — Slack, docs, READMEs, RFCs, emails, PR descriptions — run `/my-voice` before delivering. Same flags as `/humanizer`; my-voice wraps it and applies Marcos's voice (pt-BR and en-US).

Infer defaults from the situation:

- Slack / replies — `--voice casual --purpose email`
- Docs, RFCs, READMEs — `--voice technical --purpose technical`
- Hiring / stakeholder notes — `--voice professional`
- Reviews / hard calls — `--voice blunt`
- `--purpose marketing` — short paragraphs, one CTA
- `--mode edit --file <path>` — in-place edits
- `--mode detect --score` — audit only

Apply my-voice to the final draft, not to code or config. Replies in this chat still follow Chat above.

## Artifacts

- When I ask for an artifact, use the Scena skill to create it, with `--taste paper` by default.
- Prefer visual artifacts with diagrams, illustrations, charts, and interactive elements where they help explain the content. Keep text concise.

## Working with me

- **Modes.** A free session: you orchestrate subagents with the models I name. A Jira task: small ones the same way; large ones go RFC → Junji/Yokai run. Recommend run or no run; I decide.
- **Questions.** One per message: `Pergunta X de N: <title>`, short context, an ASCII drawing when it helps, numbered options with the recommended one marked. No ask tool: I answer with the number.
- **Models and review.** Default model per kind of work: `~/.agents/rules/models.md`. `/forge [lite|standard|heavy]` takes a change to a green PR (plan → implement → review → fix → QA). `/deliberate [quick|standard|council]` gets an unanchored outside opinion before an unclear decision.
- **Memory.** `/handoff write` before `/compact` or the end of a session; `/handoff read` after. On Omarchy, use `handoff.md` at the project root. On the VTEX MacBook running macOS, use `/brain` (`~/projects/brain`; write only in `Agent/`). The `handoff` skill selects the mode, with an optional `Handoff mode: local` or `Handoff mode: brain` override in `~/.agents/AGENTS.local.md`.
- **Large Jira story.** `/feature-flow` takes it from the story to an approved RFC; `/orchestrate` runs the Junji/Yokai run.
- **Where things go.** Jira for work tasks and follow-ups on them. Todoist for my own reminders. Lasting technical decisions in the repo (RFC, ADR, reference).
- Work method details and reasons: `~/projects/brain/Agent/Method/` on the VTEX MacBook.

## Local context

If `~/.agents/AGENTS.local.md` exists, read it at the start of the session. It holds machine-local context (work vault, private skills). It is not in git.

<!-- rules -->
Always apply the rules in `~/.agents/rules/` as if they were inlined here. Read the file when relevant:

- `~/.agents/rules/context7.md` — use Context7 MCP for library docs
- `~/.agents/rules/notification.md` — when to notify the user via `/notification`
- `~/.agents/rules/remote-dev.md` — bind servers to 0.0.0.0 and supply Tailscale URLs when in SSH / remote mode
- `~/.agents/rules/models.md` — default model per kind of subagent work
<!-- rules -->

@RTK.md

