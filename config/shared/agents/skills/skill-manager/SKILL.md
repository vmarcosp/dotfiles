---
name: skill-manager
description: Manage Marcos's dotfiles skills. Use when creating, editing, moving, listing, auditing or removing skills by OS, device or private scope.
---

Resolve the checkout from the real path of this file. Work on source directories. The installer builds the view in `~/.agents/skills`.

## Choose scope

For create or move, use the scope Marcos specified. If missing, ask once in chat, mark the recommended option and wait for his answer.

| Option | Scope | Source directory |
| --- | --- | --- |
| 1 | All machines | `config/shared/agents/skills` |
| 2 | macOS | `config/macos/agents/skills` |
| 3 | Both Omarchy machines | `config/omarchy/agents/skills/shared` |
| 4 | Omarchy PC | `config/omarchy/agents/skills/pc` |
| 5 | Omarchy MacBook | `config/omarchy/agents/skills/macbook` |
| 6 | Private on this machine | `~/.local/share/dotfiles/private-skills` |

Recommend the broadest scope where all dependencies exist. Keep private material outside Git. Same-name variants can coexist in disjoint scopes, as with handoff. Flag overlapping names before writing.

## Actions

- **Create or edit** — Invoke `writing-great-skills` first. If the runtime cannot invoke it, read `../writing-great-skills/SKILL.md` and apply its guidance. Set a specific trigger and checkable completion criteria. Exercise a representative request and check relative references.
- **List or audit** — Group sources by scope. Compare them with the active links and report missing SKILL.md files, broken links, collisions and unexpected entries. Leave the filesystem unchanged.
- **Move** — Move the whole skill, including resources. Check sibling links and references in rules and documentation.
- **Remove** — Check callers and package ownership. Remove only the requested skill and its obsolete references. Keep external sources intact. Koi manages junji and yokai together.

After changes, update the public inventory for versioned skills. Run `./install.sh --skills` and `./install.sh --check` from the repo. Verify the resolved path on the current machine, or its absence for another scope. Run `bash tests/bootstrap.sh` for cross-profile changes.
