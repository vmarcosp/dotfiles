---
name: rex
description: Use the rex CLI to manage Rex sessions, open tabs, arrange panes, run commands, inspect terminal output, and control connected Rex apps.
metadata:
  rex-stub: "2"
---
<!-- Installed by "rex skill setup". Remove it with "rex skill remove". -->

Run `rex __internal skill --feature-session-naming=false` and follow the guide it prints. The guide comes from
the installed Rex CLI, so it describes the commands available in that version.

Running outside a Rex terminal (no `rex` on PATH), or asked to use the `worktree` command: read `references/outside-rex-and-worktree.md`.

If the command fails, the installed Rex version predates the guide. Start with
`rex whoami --json`, then use `rex --help` and `rex COMMAND --help`.
