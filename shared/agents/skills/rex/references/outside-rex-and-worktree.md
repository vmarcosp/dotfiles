# Using rex from outside a Rex terminal, and the `worktree` command

## Reach the CLI
- Agents run by Atena/Hermes are not inside a Rex terminal: no `REX_BLOCK`, `rex` not on PATH.
- The binary lives in the app bundle: `/Applications/Rex.app/Contents/Helpers/Rex Server.rex/Contents/MacOS/rex`. Quote the path (it has spaces). Find it with `find /Applications/Rex.app -iname rex -type f -perm +111`.
- `rex ls` lists sessions. `rex session inspect <SESSION> --json` takes the session as a positional argument, not `-s`.
- Without `REX_BLOCK`, pick the session from the user's request. Ask when more than one fits.

## `worktree` command (Marcos's script, `~/.local/bin/worktree`)
- Usage: `worktree [--detached] <branch>` and `worktree remove <branch>`. Run it inside the repo.
- It runs `git worktree add` at `~/.worktrees/<repo>-wt-<branch, / -> ->`, copies `.env*` files, runs the package manager install. The branch starts from the current HEAD, not from a guaranteed fresh `main`: fetch and check out `main` first when the task says "from main".
- It opens the tab only when `REX_BLOCK` is set and `rex` is on PATH: `rex window new <branch> -c <path>`. The tab lands in the session that holds `REX_BLOCK`. `--detached` keeps focus where it is.
- To open the tab in a chosen session from outside Rex: set `REX_BLOCK` to a block ID of that session (from `session inspect --json`) and prepend the rex binary directory to PATH.
- The tab step can still fail from outside Rex with `session target default is ambiguous` (the worktree is then created, the tab is not). Open the tab yourself: `rex window new <branch> -s <SESSION> -c <worktree path> --focus=false --json -- <agent-command>`. Check `rex ls` for the session label first.
- To base the worktree on `origin/main` without touching the user's checkout (often on another branch): `git fetch origin main:refs/remotes/origin/main`, then `git branch <branch> origin/main`, then `git branch --unset-upstream <branch>` (so a push cannot target main), then run `worktree`. It reuses an existing local branch.
- The command creates a branch and runs an install: confirm session and base with the user before running. A bare "Ok" means the recommended option.

## Drive a program in a tab
- Start the program directly in the new tab (`-- <agent-command>`), not by typing it into a shell.
- Wait a few seconds, then `rex capture -b <block> --trim` to confirm the prompt is ready.
- Choose the agent command from the user's request or the current harness. Send the requested input with `rex send -b <block> '<input>'`, then submit with `rex send-key -b <block> Enter`. Capture the result and report it. Use the selected harness's remote-session command if the user requests a remote link.
