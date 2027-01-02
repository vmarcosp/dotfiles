---
name: orchestrate
description: >-
  Supervise Junji/Yokai runs from an approved RFC. Use when asked to orchestrate,
  prepare, start, watch or close a run, review phases or resolve a halt.
---

Delegate implementation. Review the results and read [references/traps.md](references/traps.md)
before accepting any phase.

## Setup

Install only this skill with
`npx skills add https://github.com/vmarcosp/dotfiles/tree/main/config/macos/agents/skills/orchestrate --skill orchestrate`.
Resolve `SKILL_DIR` to the absolute directory containing this SKILL.md.
Use Bash on macOS or Linux, Git, standard shell utilities, a trusted worktree and a private log directory.
Use a harness with independent agents and background execution or polling. Install Koi separately
with the matching Junji and Yokai skills, the `yokai` CLI and a configured model backend.
Rex is optional. For GitHub checks in the traps guide use authenticated `gh` or the project's equivalent.

Choose the project's workflow before preparing a run. Keep it across restarts.

- **Brain workflow** for Marcos's configured work projects. Use the `brain` skill to resolve
  the configured vault. Read `Working modes.md` and `Working with Marcos.md` under its `Agent/Method/` directory.
  Require the approved RFC and Jira story. Use `/feature-flow` first if either is missing.
  Create the epic folder and run log if missing at
  `Agent/<Project>/<EPIC> <name>/Runs/<STORY> <run> — decisions.md`.
  Use the Brain `/handoff` skill, `~/.agents/rules/models.md` for tiers and
  `~/.agents/AGENTS.local.md` for organization policy links when present.
- **Standalone workflow** by default without Brain integration. Use an approved RFC and a run ID.
  Keep `decisions.md`, `handoff.md` and `State.md` in a private directory outside Git for this run.
  Write and read the handoff there directly. Include the RFC, run log, current phase, decisions,
  open approvals and next action. Use Jira only for projects that require it.
  Follow project model rules or agree on available model tiers and effort with the user.

For standalone runs, use a separate independent agent for deliberation if `/deliberate` is unavailable.
Use documented project procedures for PR creation, review, QA, fixes and consolidation when the
named helper skills are absent. Preserve all gates. If a required tool, procedure, approval or
configured Brain resource is missing, stop at that step and report the missing requirement.

## Mandate

Decide alone only when the action is reversible and non-destructive.
Get separate user approval for each of these actions.

- Force-push, delete a branch, file, tag or store, reset or discard work.
- Change a gate, sensor or verification bar, or open a `[gated]` phase.
- Edit an approved RFC beyond status and links.
- Sign a CLI in or out, switch accounts or exceed agreed spending.
- Post to Slack or publish externally.

For unclear decisions, use `/deliberate` at a level that fits the stakes.
Give the independent reviewer the situation, evidence and options. Withhold your conclusion.
Record their opinion and your decision.

## 1. Prepare

1. Record the mandate below the run log heading. Include the worktree, branch, base commit,
   RFC and other links, workflow, model choices and log paths.
2. Junji: spawn one named **medium-tier** subagent and keep it alive across verbs (`begin`, `plan`, `refine`).
   Answer its grill questions from the RFC and the rules; bring the user only real decisions, one at a time.
3. Yokai with the user, not delegated: `/yokai sensors` (smoke the checks; a known failure is approved
   explicitly), `/yokai assess` (tiers and models per phase), `yokai doctor --probe` green.
4. Ask the user how many iterations Yokai may run at most. Offer `2` as the default, but wait for the user's
   answer; do not treat silence as acceptance. If the user already specified the limit for this run, use it.
   Record the agreed positive integer in the run log.
5. Write the handoff (Brain uses `/handoff write`), including the agreed iteration limit and start command. The user
   usually runs `/compact`; start the run only in the fresh context after reading the handoff (Brain uses `/handoff read`).

Done when doctor is green, tiers and the iteration limit are approved by the user, the run log exists and
the handoff names the start command.

## 2. Start and watch

1. Read the agreed iteration limit from the handoff or run log. Ask the user if missing.
   Set `worktree` and `log` to absolute paths. Use a fresh log outside the repo.
   Export `YOKAI_ARGS="--headless --max-iters $limit"` in each launcher and watchdog shell.
   The launcher defaults to two iterations and rejects `--allow-gated`. Always pass the approved limit.

   ```bash
   bash "$SKILL_DIR/scripts/run-yokai.sh" start "$worktree" "$log"
   bash "$SKILL_DIR/scripts/run-yokai.sh" status "$log"
   ```

   With the Rex CLI, `REX_SESSION` and `REX_BLOCK`, the launcher opens a right pane without taking focus.
   Read its output with `rex capture -s "$REX_SESSION" -b "$(cat "$log.block")" --trim`.
   Never type into the pane. Closing it kills the run.
   Outside Rex the launcher uses `nohup`. Both modes write the same log.
   To stop the run and keep any pane open, use `bash "$SKILL_DIR/scripts/run-yokai.sh" stop "$log"`.
   If status reports `UNVERIFIED`, check the live process manually. Legacy logs lack a wrapper identity.
   Use a fresh log only after confirming that no run remains active.
2. Start the watchdog in the background with the same exported `YOKAI_ARGS`.
   Use `bash "$SKILL_DIR/scripts/watchdog.sh" "$worktree" "$log"`.
   An optional third argument is a trusted shell precheck that runs every tick.
3. If the harness cannot deliver background completion events, poll the watchdog process and capture
   its exit status and output. On each watchdog exit, act, log one entry (time, phase, what happened, decision, the consultant's view if
   asked, how to undo) and restart the watchdog only if supervision continues.

   - `NEW_COMMIT` → review the phase: `git show --stat`, the phase plan's Outcome, the judge lines in the
     log; for e2e claims, the build transcript. Note follow-ups for the post-run list.
   - `HALTED` / `STALLED` / `DEAD` / `STOPPED` / `PRECHECK_FAILED` → read the log tail.
     Decide within the mandate and escalate otherwise. A defect found mid-run that later phases do not depend on goes to the post-run
     list instead of stopping the run.
   - `FINISHED` → go to 3.
4. Tell the user about each phase in a few lines; between phases, answer the user's questions without touching
   the run's worktree.

Done for a phase when it is reviewed and logged.

## 3. Post-run

Apply the mandate before any external action or deletion. Follow the project PR policy.

1. Run the e2e suite once from the place that rebuilds; fix real breaks first.
2. Push and open the PR (repo's `open-pr` skill).
3. Review: a **high-tier** agent for a run or a large PR (`/code-review … --comment`), a **medium-tier** agent for a small one.
4. QA: an agent with the repo's QA skill, preflight first (sign-in, budget, services up); write its
   report to the evidence folder if the agent cannot.
5. Fixes: group findings by area and give each group to one agent, serially in the same worktree
   (parallel agents collide on hooks and builds), or in separate worktrees. Each group follows the fix
   and verify steps of `/forge`.
6. Consolidate on the same PR, **before the merge**: `/junji consolidate` and the repo's `consolidate`
   skill turn the plan into reference docs, set the RFC to Implemented (and its ADRs' status), rewire
   links and remove `.koi/` with `git rm`. The merge must never land the run's plan on main.
7. CI green, per the organization's PR policy (review bots: blockers only after round one; the user
   marks the manual checks).
8. The user's manual QA; merge and release (user only); close the Jira story with PR and release links when applicable.

Done when the PR is merged and released with no `.koi/` on main, the run log has a closing entry and
`State.md` is updated.
