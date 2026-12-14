# Verb: `next` — run one phase end to end

**One phase per execution.** A human types "do the next task"; an autonomous driver calls this in a
loop (`references/autonomous-driver.md`).

The recipe is the run's own copy of the method: **read `.koi/run/METHOD.md` and run its seven
steps** (load state, phase research, write the phase plan, implement, verify, compact the card,
commit) for the current card. That file is the single source for the steps, the board moves, and
the Report; a project may have customized it, and its copy wins. Done when METHOD's per-phase
definition of done holds, or you halted and reported why.

While running those steps:

- Write the phase plan as a **how-to contract** per `references/docs.md`, from
  `templates/phase-plan.template.md`.
- Phase research (step 2) only opens what the card names. It is distinct from the `research` verb,
  which writes cited notes under `.koi/run/researches/` for `plan` / `grill`.
- A **fix phase** appended by `review` is an ordinary phase: same steps, same reuse of its
  `phases/phase-NN-*.md`.
- `koi` missing → the skill's **Requires koi** rule.
- Chat like `references/chat.md`; report per `METHOD.md › Report`. A halt reports the failing
  check and its cause.

## Options

- **`--subagent`**: this window delegates the phase and runs none of the steps itself.
  1. Ask the harness for one isolated **subagent**, by capability rather than by a vendor tool
     name. It starts without this window's transcript.
  2. Its task: re-read `.koi/run/` and run `/junji next` with no options, one phase. If the prompt
     that invoked this window says the run pre-authorized gated phases, include that one sentence
     in the task; that sentence is the only source of the authorization, and it is passed along in
     the task alone, never written to CONTEXT, METHOD, or the board. Without it, a gated phase
     halts inside the child.
  3. When the child finishes, post its Report here (`Phase N of M`, `Next action`, the win or the
     halt) and stop: one child, one phase, whatever the result.

  If this harness cannot start a subagent, stop and say so, leaving the board, the phase plan, and
  the tree untouched.
