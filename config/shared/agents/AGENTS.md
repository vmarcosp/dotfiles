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

## Artifacts

- When I ask for an artifact, use the Scena skill and invoke `taste-lume` by default. Follow its freeform HTML workflow unless I request another visual style.
- Publish new Scena artifacts to the authenticated personal organization on https://artifacts.marcos.id by default, on every device. Return the verified private browser link. Use a different destination only when I request it or the artifact already belongs there.
- Prefer visual artifacts with diagrams, illustrations, charts, and interactive elements where they help explain the content. Keep text concise.

## Working with me

- **Git worktrees.** Before a development task, fetch the remote and start from the current remote default branch or an explicit dependency. Put every new development worktree in `~/.worktrees/<repo>-wt-<branch>`. Use the canonical checkout name and replace branch slashes with hyphens. Never switch the canonical checkout. Only fast-forward it when idle, clean and on the default branch. Preserve and report WIP or divergence.
- **Modes.** A free session: you orchestrate subagents with the models I name.
- **Questions.** One per message: `Pergunta X de N: <title>`, short context, an ASCII drawing when it helps, numbered options with the recommended one marked. No ask tool: I answer with the number.
- **Models and review.** `/forge [lite|standard|heavy]` takes a change to a green PR (plan → implement → review → fix → QA). `/deliberate [quick|standard|council]` gets an unanchored outside opinion before an unclear decision.
- **Memory.** The session owner decides when context needs a reset. Prefer compact during active work. Use clear or a new chat between completed tasks. Preserve drafts and running work. Use `/handoff write` only when resumption needs it, then `/handoff read` on return. Avoid scheduled resets and token thresholds.
- **Junji.** During `/junji plan`, use `/qa` to define acceptance criteria, runnable checks and evidence in the verification bar. Carry them into phase plans and verify them before sealing. During `/junji review`, apply `/review` within the verb's diff, severity and reporting rules. Preserve stage boundaries and gates. On next, coder, judge and seal, load only matching in-repo Must skills.

## Rules on demand

Read the relevant file before starting the corresponding task.

- Library, framework, SDK, API, CLI or cloud service questions — `~/.agents/rules/context7.md`.
- Remote development, SSH, or delivery of any localhost app, preview, or local file — read `~/.agents/rules/remote-dev.md` immediately before delivery. In Rex, check the current client each time, including in already-running conversations.
- Model selection for delegated work — `~/.agents/rules/models.md`.

Use Todoist for personal reminders. Keep lasting technical decisions in the repository.

@RTK.md
