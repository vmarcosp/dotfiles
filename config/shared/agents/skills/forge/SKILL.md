---
name: forge
description: Take a change from a task to a green, ready pull request with a configurable plan → implement → review → fix → QA → verify loop, with a preset weight (lite, standard, heavy) and per-role overrides (who plans, who implements, which model reviews at which level, how many rounds, QA or not). Use when Marcos asks to implement, fix or finish a PR with agents, says "forge", "/forge lite|standard|heavy", "make the PR green", "implement and review", or when a post-run or a small task needs code, a review and the fixes.
---

`/forge [lite|standard|heavy] [task] [role=value …]`. The orchestrator (this session) runs the loop and
owns the result. Default models per kind of work: `~/.agents/rules/models.md`; a preset or an override
wins over it, and Marcos's words win over both. The PR policy of the repo's organization (review bots,
required checks, force push), when there is one, is linked from `~/.agents/AGENTS.local.md`.

Tiers resolve to a model and effort through `~/.agents/rules/models.md`. `session` uses the
current session; `none` skips the role. A model override is `model:<name>:<effort>`.

## Roles and values

| Role | Values | What it sets |
|---|---|---|
| `plan` | `session` · `low` · `medium` · `high` · `none` · model override | Planner |
| `impl` | `session` · `low` · `medium` · `high` · model override | Implementer |
| `review` | `none` · `low` · `medium` · `high` · model override | Independent reviewer |
| `rounds` | `1` · `2` | Review rounds; the second runs only if a fix changed the design or touched unreviewed code |
| `fix` | `session` · `low` · `medium` · `high` · model override | Fixer |
| `qa` | `none` · `low` · `medium` · `high` · model override | Agent with the repo's QA skill, preflight first |
| `bots` | `1` · `<n>` | Rounds of review-bot findings to fix; after them, blockers only, or close (Marcos decides) |

## Presets

| Preset | plan | impl | review | rounds | fix | qa | For |
|---|---|---|---|---|---|---|---|
| `lite` | session | session | medium | 1 | session | none | A small change |
| `standard` | session | low | medium | 1 | low | none | The default |
| `heavy` | medium | low (medium for judgment) | high | 2 | low | medium | A large PR, a post-run, a risky area |

No preset given: pick one from the diff size and risk, and say which and why in one line before
starting. Overrides apply on top: `/forge standard review=high`, `/forge heavy qa=none`.
Marcos can name a model and effort explicitly, for example `review=model:<name>:high`.

## Steps

**Inputs.** The task (issue key, RFC section, findings list or Marcos's words), the repo, the base
branch and whether a PR exists. Work in a worktree from the base, never in Marcos's main checkout.

1. **Plan** (when `plan` is not `none`): the planner writes the slices and the checks that define done
   for each. `session` plans inline; a tier or model selects a named subagent kept alive for later questions.
2. **Implement.** Brief the implementer with the task, the worktree, the repo's `AGENTS.md`/`CLAUDE.md`
   (gates, commit format, boundaries), the exact checks that define done, and what it must not do (no
   force push, no `--no-verify`, nothing outside the scope). It commits, runs the gates, pushes with a
   plain push and opens the PR with the repo's PR skill when none exists. Check its gate claims against
   the commands' output, not its summary.
3. **Review** (when `review` is not `none`): the reviewer reads the diff against the base and the source
   of truth (RFC, story, findings) and returns ranked findings (blocker, should-fix, nit), each with
   file, line and a concrete failure. It does not fix. Prefer `/code-review <PR>` using the resolved model and effort
   when the repo has no review skill of its own. Classify each finding: fix now, follow-up, rejected
   with a reason. Brief it with the code, not your conclusion.
4. **Fix.** The fixer applies, in one round: fix-now findings, review-bot comments per the PR policy
   (fix or answer each), and every red CI check; it answers each thread it addressed. Repeat 3–4 only
   within `rounds`.
5. **Proof of work.** Attach evidence to the PR itself. Use video whenever possible. For UI changes,
   record a before/after video or demonstrate the change against the input. Record at different
   resolutions (e.g. desktop and mobile). Use the repo's video skill if it has one. When video is not
   possible, attach command output, build/e2e transcripts or screenshots, plus the tested SHA.
   Whenever the proof includes video, deliver one responsive HTML page with every final clip,
   including clips recorded during QA. Label each workflow, viewport and tested SHA. Use inline
   players with controls, seeking and `playsinline`. Verify each clip on the served page.
   Lead the proof section of the final reply with the page URL. Keep individual files optional.
   For Marcos on iPad or another Tailnet device, use the Scena skill to serve a read-only page
   and return its MagicDNS URL and Tailscale IP fallback. Verify both from a fresh browser.
   If the embedded videos exceed Scena's limit, use a private page with adjacent MP4s served
   over the Tailnet with byte-range support. Keep private URLs and credentials out of public PRs.
   Keep the PR evidence accessible to reviewers independently of Marcos's private page.
   For each fix-now finding, include `file:line` and the command that proves the fix. As
   orchestrator, check the evidence against the worker's claims before accepting the step.
6. **QA** (when `qa` is not `none`): an agent with the repo's QA skill against the requirements, after a
   preflight (sign-ins, model budget, services reachable). It posts the QA report as a Markdown PR
   comment or in the PR body (not a chat-only summary); findings go back to step 4.
7. **Verify and report.** `gh pr checks <n>`; `gh pr view <n> --json mergeable,headRefOid`; no
   unanswered threads. Tell Marcos in a few lines: PR, head SHA, checks, what is left for him (approval,
   manual checks, merge) and the follow-ups filed.

## Always

- One agent works in a worktree at a time; another may only watch CI. Parallel agents collide on hooks,
  builds and ports.
- Brief agents to run long commands in the foreground with a timeout, never in the background while
  ending their turn. Check them actively about every 20 minutes (`git log`, `pgrep`), not only on notices.
- After every push: `mergeable`. A PR in conflict with its base runs no CI and says nothing; a rebase
  needs Marcos's force-push ok.
- A failing e2e is real until it fails alone: rerun it with nothing else running on the machine before
  calling it flaky.
- Review bots review the whole PR on every push. After the agreed `bots` rounds, stop chasing new
  findings: defer or contest them in their thread.

Done when CI is green or every red check has a stated owner, the PR is mergeable with proof of work
attached, and Marcos has the PR summary including that evidence.
