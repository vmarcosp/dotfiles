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

Never use `/my-voice` for skills, agent instructions (including `AGENTS.md` and `AGENTS.local.md`), code or configuration. For mixed changes, apply it only to the final human-facing prose. Chat replies follow Chat above.

## Artifacts

- When I ask for an artifact, use the Scena skill to create it, with `--taste paper` by default.
- Prefer visual artifacts with diagrams, illustrations, charts, and interactive elements where they help explain the content. Keep text concise.

## Working with me

- **Modes.** A free session: you orchestrate subagents with the models I name.
- **Questions.** One per message: `Pergunta X de N: <title>`, short context, an ASCII drawing when it helps, numbered options with the recommended one marked. No ask tool: I answer with the number.
- **Models and review.** `/forge [lite|standard|heavy]` takes a change to a green PR (plan → implement → review → fix → QA). `/deliberate [quick|standard|council]` gets an unanchored outside opinion before an unclear decision.
- **Memory.** `/handoff write` before `/compact` or the end of a session; `/handoff read` after.

## Rules on demand

Read the relevant file before starting the corresponding task.

- Library, framework, SDK, API, CLI or cloud service questions — `~/.agents/rules/context7.md`.
- Remote development or an SSH session — `~/.agents/rules/remote-dev.md`.
- Model selection for delegated work — `~/.agents/rules/models.md`.

Use Todoist for personal reminders. Keep lasting technical decisions in the repository.

@RTK.md
