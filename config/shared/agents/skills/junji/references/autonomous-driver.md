# Autonomous driver — looping `next` without a human

Read this when the user wants the project to run unattended, or asks you to write or debug a driver.
A **driver** is a thin supervisor that replaces the human who types "do the next task". It carries
no work-intelligence: it spawns a fresh window per phase and verifies, on disk, the contract `next`
already guarantees. A fresh process is a clean context window, so state transfers through
`.koi/run/`, never through a resumed conversation.

The shipped driver is **yokai**. Point the user at it before writing a custom one:
[run](https://www.getkoi.dev/en/docs/yokai/run),
[Plan → Build → Seal](https://www.getkoi.dev/en/docs/architecture/build-loop),
[recovery](https://www.getkoi.dev/en/docs/architecture/recovery). It needs only the repository
files (the copied METHOD and CONTEXT are binding), not this skill.

## Precondition

The project is already planned: `begin` → `plan` → `refine` ran, so the board has cards. A driver
only loops `next`. Planning, grilling, `iterate`, `review` and `brief` stay with the human. A **fix
phase** that `/junji review` appended is an ordinary card to the driver.

An agent may also stand where the human stands at yokai's Halts: it starts `yokai --json`, reads the
halt code and acts by a fixed table. That is the yokai skill's `steer` operation
(`yokai guidance steer` prints it), not a driver.

`/junji goal` is a different thing: one window asking the harness for a goal that repeats
`/junji next --subagent`, with no fresh process per phase, no recovery and no cost ceiling.

## The loop

1. Read `.koi/run/BOARD.json` and take the current card (the one in `planning` / `building` /
   `sealing`, else the first `todo`). None left → step 4.
2. A gated card → **halt for a human**, unless a human explicitly pre-authorized gated phases for
   this run (yokai: `--allow-gated`). Standing directives bind either way.
3. Spawn a **fresh** agent process. Resolve the assigned phase tier through the available backend's model configuration (or `~/.agents/rules/models.md` for Marcos's tiers). For example:

   ```bash
   yokai turn <backend> --model <id> --effort <effort> \
     "Read .koi/run/METHOD.md and do the next task"
   ```

   Then verify the contract held, all three:
   - the card is `"status": "done"`;
   - a new commit exists (`git HEAD` advanced) and the tree is clean;
   - the verification bar from `.koi/run/CONTEXT.md` re-runs green (every `.koi/sensors/*.sh`).

   All three hold → back to step 1. Any miss → halt, after at most **one** retry in a fresh window
   for a stalled phase.
4. No runnable card: surface `/junji consolidate` for a human and exit 0. Consolidate deletes
   `.koi/run/`, so the human runs it; they may `/junji iterate <request>` instead and relaunch.

## Halt conditions

- **Gated card** without pre-authorization: halt for a human. Not a failure.
- **Broken contract**: card not `done`, gate red, or work left uncommitted. Report it as it is; a
  failed valid check is kept and reported, never swapped for an easier bar.
- **Stall**: two consecutive fresh windows fail to advance the same card.
- **Budget**: when the driver has a cost or token ceiling, check it before each phase's turn.

The driver decides nothing about the code. The verification bar defined in `plan` does the quality
assurance, which makes a strong, stable bar the highest-leverage choice for an unattended run.

Run on the project's dedicated branch, honoring the push policy in
`.koi/run/CONTEXT.md › Standing overrides`, and keep a **run ledger**: one line per phase with the
phase id, session, turns, cost and gate result, so a human can audit the run afterward.
