---
name: commit-sync
description: Commit the requested changes and sync the current branch with its upstream, resolving compatible conflicts. Run only when Marcos explicitly requests commit-sync.
disable-model-invocation: true
---

1. Inspect the worktree, current branch, upstream, staged and unstaged changes, untracked files and outgoing commits. For a confirmed continuation of this sync, resume at the current conflict below. Otherwise stop on a detached HEAD, an unrelated unfinished Git operation or an unclear target. Fetch the upstream. Ask before publishing unrelated commits.
2. Select changes from the requested scope. Preserve unrelated edits and staging. Exclude credentials, private files, machine state and local Codex trust changes. Avoid the shell function named commit-sync because it stages the whole directory. If unrelated staged work could enter the commit, isolate the requested paths or ask about the overlap.
3. Review the exact patch, run whitespace checks and relevant tests. For dotfiles run `bash tests/bootstrap.sh`, `bash tests/migration.sh` if present, and `./install.sh --check`. Stop on failures.
4. Commit with a concise description. Skip an empty commit. Fetch again and record the local and upstream SHAs. Fast-forward when possible. If histories diverge, rebase only unpublished commits in scope onto the upstream. If local edits block integration, preserve them and report the blocker. Never auto-stash, discard edits or force push.
5. Resolve conflicts using the procedure below. Verify the integrated diff against the fetched upstream, check for leftover markers and rerun the relevant tests after integration. Push only after the operation finishes and checks pass.
6. Push only the current branch to its tracked remote branch. If the remote advances, fetch and repeat integration and verification before retrying. Verify the remote SHA matches HEAD. Report the commit, conflict resolutions, tests and remaining local changes. If already synced, report that directly. For dotfiles include only the commands needed on the other machines.

## Resolve conflicts

1. Inspect `git status`, `git diff --name-only --diff-filter=U` and `git ls-files -u`. For each path, compare the available base, current and incoming versions with `git show :1:path`, `:2:path` and `:3:path`. During rebase, stage 2 includes upstream and previously replayed commits. Stage 3 is the commit being replayed. Check `git rebase --show-current-patch` and surrounding code for intent.
2. Resolve compatible changes directly, hunk by hunk. Preserve both intentions and remove duplicate edits. Regenerate derived files with the project's tooling after resolving their inputs. Never choose an entire side by default.
3. If intent remains unclear or a resolution would lose work, leave that path unresolved. Resolve independent paths first. Ask Marcos one numbered question in chat naming the file, the competing behaviors and the recommended choice. Keep the operation open and wait. Resume from the actual Git state after his answer. Never silently skip a commit or abort the operation.
4. Stage only resolved paths with `git add -- <path>`. Use `git rm -- <path>` only for an explicitly approved deletion. Inspect `git diff --cached`, run `git diff --cached --check` and confirm `git ls-files -u` is empty. Continue with `GIT_EDITOR=true git rebase --continue` or, for a confirmed merge, `GIT_EDITOR=true git merge --continue`. Repeat for each conflict. If a different error stops Git, report it before proceeding.
