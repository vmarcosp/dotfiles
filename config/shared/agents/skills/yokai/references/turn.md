# One agent turn (`yokai turn`)

`yokai turn <agent> [prompt]` hands one prompt to another coding agent and prints what it
does. That agent starts **cold**: it sees none of this conversation. It acts without asking
and may edit the repository. Nothing checks its work, so you verify it.

## Steps

1. **Name the recipe** the request fits: image, code task, review or free prompt (below).
   Done when you can say which check will prove the result.
2. **Settle the agent and the model.** Take what the user named, then what this
   conversation already used for the same recipe. Look up the rest: `yokai turn --list`
   prints the agents, `yokai turn --list <agent>` that agent's models, the default marked
   `*`. Ask the user for the agent when it is still open, with the installed agents as the
   options. Ask for the model only when the user wants a specific one or the default
   failed. Done when you hold one installed agent, and a model id or the default.
3. **Write a cold prompt.** State the task, the files it touches, what done looks like and
   what to report back. Done when a reader holding only that prompt could do the task.
4. **Run it** from the repository root, with a timeout of ten minutes or in the
   background. A long prompt goes on stdin (`-`). Stdin is then the whole prompt, so the
   instructions come first:
   `{ echo "<instructions>"; git diff; } | yokai turn <agent> -`.
   Done when the command exited and you read its exit status and the agent's text.
5. **Verify with the recipe's check**, then tell the user what the agent did and what you
   checked. Done when the check ran, or you told the user why it could not.

## Recipes

**Image, generate or edit.** In the prompt, name the output path, the size or aspect
ratio, and the agent's image-generation tool. Pass the same path to `--wait-for`. For an
edit, name the reference image and a different output file. Check: open the file and look
at it.

**Code task.** Start from a clean `git status`, so the diff afterwards is the agent's.
Check: read every hunk of `git diff`, then run the project's own checks. Outside a Git
repository, have the prompt ask for the list of files changed, and read each one.

**Review or second opinion.** Send the material on stdin. The instructions say what to look
for and "report only; leave every file as it is". Check: `git status` shows no change.
Relay the findings as that agent's opinion, next to your own.

**Free prompt.** Any other request. Check: the thing the prompt asked for exists.

## Reading the result

| Exit status | Meaning | Next |
| --- | --- | --- |
| `0` | The agent ended its turn | Read its text: a refusal or an account error also ends `0` |
| `1` | The turn failed: not installed, not logged in, crashed, timed out | Show the user the closing line |
| `2` | The agent stopped early, or the `--wait-for` file did not appear | Treat the work as partial |

With `--wait-for`, the line `turn ended; waiting for <file>` means the agent is still
working in the background. Let the command finish.

- **The default model can be unusable on the user's account.** The turn ends `0` with the
  provider's error as text. Run again with another model from `--list`.
- **Image tools vary by agent and account.** An agent may have none, or its provider may
  refuse; its text says which. Offer the user another agent from `--list`.
- **The other agent writes under the user's home** (its logs, its login). When your
  commands run in a sandbox, run `yokai turn <agent>` and `yokai turn --list <agent>`
  outside it from the first try, each one: a permission granted to one command does not
  carry to the next. A failure such as `EPERM` on a path under the home is this. Plain
  `yokai turn --list` starts no agent and runs anywhere.
- **Work an agent leaves running dies with the turn.** It survives when the agent reports
  it as a subagent, or when `--wait-for` names its output file. Image jobs are the common
  case.
