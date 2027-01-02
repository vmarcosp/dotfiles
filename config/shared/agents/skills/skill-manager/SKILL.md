---
name: skill-manager
description: Manage Marcos's dotfiles skills. Use when creating, editing, moving, listing, auditing or removing skills by OS or private scope.
---

Use the Dotfiles worktree selected for this task. Otherwise check the current Git root,
then the Git root containing the resolved path of this file. Verify `install.sh`, `lib/skills.sh`
and `config/shared/agents/skills/skill-manager/SKILL.md` in the intended checkout.
If the target is missing or ambiguous, ask for its path before making changes.
Edit source directories only. The installer builds the view in `~/.agents/skills`.

## Choose scope

For create or move, use the scope Marcos specified. If missing, ask once in chat, mark the recommended option and wait for his answer.

| Option | Scope | Source directory |
| --- | --- | --- |
| 1 | All machines | `config/shared/agents/skills` |
| 2 | macOS | `config/macos/agents/skills` |
| 3 | Omarchy PC | `config/omarchy/agents/skills` |
| 4 | Private on this machine | `~/.local/share/dotfiles/private-skills` |

Recommend the broadest scope where all dependencies exist. Keep private material outside Git. Same-name variants can coexist in disjoint scopes, as with handoff. Flag overlapping names before writing.

## Actions

- **Create or edit** — Invoke `writing-great-skills` first. If the runtime cannot invoke it, read `config/shared/agents/skills/writing-great-skills/SKILL.md` in that checkout and apply its guidance. Set a specific trigger and checkable completion criteria. Exercise a representative request and check relative references.
- **List or audit** — Group sources by scope. Compare them with the active links and report missing SKILL.md files, broken links, collisions and unexpected entries. Leave the filesystem unchanged.
- **Move** — Move the whole skill, including resources. Check sibling links and references in rules and documentation.
- **Remove** — Check callers and package ownership. Remove only the requested skill and its obsolete references. Keep external sources intact. Koi manages junji and yokai together.

After changes, update the public inventory for versioned skills. Run `./install.sh --skills` and `./install.sh --check` from the repo. Verify the resolved path on the current machine, or its absence for another scope. Run `bash tests/bootstrap.sh` for cross-profile changes.
