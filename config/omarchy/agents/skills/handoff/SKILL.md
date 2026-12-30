---
name: handoff
description: Save and resume session context using the project's handoff.md. Use before /compact or at the end of a session ("/handoff", "/handoff write"), right after /compact or in a fresh session ("/handoff read", "resume", "where were we"), and when a task ends ("/handoff close").
---

## Local mode

Use a single `handoff.md` at the root of the current project. In Git, use the root
of the current worktree (`git rev-parse --show-toplevel`). Outside Git, use the
project root established in the session, or the current directory if none is known.

- **`/handoff write`** (or `/handoff`): create or overwrite `handoff.md` with a short
  Markdown note covering the goal, completed work, current state, relevant decisions
  or blockers, and the next steps. Include file paths, commands, and running processes
  only when needed to resume. Tell Marcos the path and that he can `/compact`.
- **`/handoff read`**: read the note, check the relevant files and current Git state
  when applicable, and verify any processes mentioned. Summarize the current state
  and continue from the next step. If the note is missing, say so and use the available
  project context.
- **`/handoff close`**: remove the project's `handoff.md` when Marcos closes the task.

Keep the note concise. No vault, epic folders, state files, run logs, or Jira workflow
are required. Leave committing the note to the user's normal Git workflow.
