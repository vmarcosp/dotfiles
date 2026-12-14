# Method

**How-to: the recipe for "do the next task."** Stable: copied verbatim by `begin`, never edited per
phase. Project facts live in `.koi/run/CONTEXT.md`; position lives on the board, `.koi/run/BOARD.json`.

> The filesystem is the durable memory. The context window is a disposable cache.
> Write every decision, plan, and learning to `.koi/run/` *before* the window ends.
> Run files live under `.koi/run/` and sensors under `.koi/sensors/`, both from the repo root.

This file governs the **execution** loop. Getting here is `begin` (scaffold) → `plan` (write
the project plan and define the verification bar) → `refine` (decompose the plan into phase cards);
from then on every "do the next task" runs `next`. After every phase is `done`, a human may
`/junji iterate` to grill more work onto the board, then `next` again.

## The board

`.koi/run/BOARD.json` holds the position: `nextAction`, the command to run next, and `tasks`, the
ordered phase **cards**. A card has `id` (`P0`, `P1`, …), `title`, `status` (`todo` → `planning` →
`building` → `sealing` → `done`), `description` (the phase's scope, then its verified outcome) and
optional `gated: true`. Keep every other field of a card as it is, including `yokai`. Carry-forward
decisions live in `.koi/run/NOTES.md`. The project plan is `PLAN.md` or `PLAN.html`, whichever exists.

`koi board status` prints the next action, progress and the **current card**: the one card in
`planning` / `building` / `sealing`, else the first `todo`. `koi board move` advances the current
card one status per call; the steps below say when to call it. Both run from the repo root. After an
interrupted call, or when Yokai already recorded a step, run `koi board status` and resume from the
status it shows. Two cards in flight → stop and tell the human to leave only one.

If `koi` is not on PATH, stop and ask the user to install it (`koi-installer.sh` from the getkoi/koi
release, then `koi setup`; the junji skill shows the exact command). Edit the same card fields by
hand only when the user explicitly declines, or in an unattended driver turn that cannot ask.

**Legacy run.** A run with `BACKLOG.md` and no `BOARD.json` keeps its Markdown format. There a card
is a `### [status] PN - Title` heading with its body, `[gated]` goes before the status tag, the next
action is the `Next action` line, and the notes are the "Carry-forward decisions" section. Edit
them by hand. When rewriting a heading, keep a tier tag (`[low]` … `[ultra]`) and drop `[plain]` /
`[swarm]`.

## On "do the next task" (= `/junji next`)

1. **Load state.** Read `.koi/run/CONTEXT.md` (including **Skills**), `koi board status`,
   `.koi/run/NOTES.md`, and this file. If `.koi/run/DESIGN.md` exists (or `CONTEXT.md › Design
   contract` names it), read it: binding for human-facing output. The phase is the current card.
   **If it is gated, stop and ask a human** (unless this run says gated phases are pre-authorized:
   e.g. an explicit `yokai --allow-gated`; standing directives still apply).
2. **Phase research.** Read the exact source files the card names and the code around them. The
   bar: faithful to current behavior AND idiomatic, clean, lint-passing. Done when, for each file
   the phase will change, you can name the existing pattern the change follows.
3. **Write the phase plan.** If the status is `building` or `sealing`, or exactly one
   `.koi/run/phases/phase-NN-*.md` already exists for this phase, **reuse it** as written
   (`iterate` and `review` write these; the driver skips Plan when one exists). Otherwise run
   `koi board move` (→ `planning`) and create the file from the phase-plan template. NN is the card
   number, zero-padded: `P0` → `.koi/run/phases/phase-00-<slug>.md`. Fill the **Explicitly out**
   list: it is what prevents scope creep. **Approach** is a numbered recipe, one bounded action per
   step. If the phase ships UI and `DESIGN.md` exists, cite it under constraints. If a Must row
   lists **plan**, follow those `SKILL.md` files while writing the phase plan.
4. **Implement.** If the status is `sealing`, skip to step 6. Otherwise run `koi board move` until
   the card is `building`. Work on the fixed branch (see `.koi/run/CONTEXT.md › Standing
   overrides`), scoped strictly to this phase. Obey `.koi/run/DESIGN.md` for human-facing surfaces
   when present. Follow `CONTEXT.md › Skills` Must rows for **next** / **coder** whose *when*
   matches this phase: read those `SKILL.md` files and the files they say to load. Available skills
   stay unloaded. Record adjacent ideas as follow-ups in the phase plan; the next phase belongs to
   the next window.
5. **Verify.** Run every documented command in `.koi/run/CONTEXT.md › Verification bar`, from
   its documented working directory. Existing `.koi/sensors/*.sh` may be reused when they implement
   that bar; scripts are optional for manual Junji. Every command must exit 0. Never weaken the bar
   to pass: fix the root cause or halt. Preserve failing checks and leave the card `building`.
6. **Compact the card.** Run `koi board move` (→ `sealing`). Move anything later phases depend on
   into `NOTES.md`. Add an **Outcome** section to the phase plan. Then run
   `koi board move --outcome "<1-2 line verified summary>"` (→ `done`): the summary replaces the
   card's description, and the next action becomes `/junji consolidate` once every card is `done`.
   (When run unattended, make the notes and the Outcome fatter and self-contained: they are the
   only memory the next window inherits.)
7. **Commit.** Conventional commit, honoring `.koi/run/CONTEXT.md › Standing overrides`. Open/update the
   phase PR if that is the project's flow. Before staging: put regenerable noise (deps, build outs,
   test/tool caches: e.g. `node_modules/`, `dist/`, `target/`, coverage) in `.gitignore` and do not
   commit it as part of the phase deliverable.
   After staging, check ONLY the staged changes for credentials (`gitleaks git --pre-commit --staged
   --redact --no-banner -v` when `gitleaks` is on PATH, else read `git diff --cached`); never scan the
   whole tree or the history. A file that should not be versioned (`.env`, a key file) → unstage it and
   add it to `.gitignore`. A secret value in the code → do not commit: replace it with a reference to
   configuration (name the variable, never the value), re-run step 5, then commit.

> **Driver split (optional).** An autonomous driver may run these steps as three acts across separate fresh
> windows: *Plan* (1-3), *Build* (4-5, possibly a self-correction loop against the gate), *Seal*
> (6-7). The driver records `planning` / `building` / `sealing` before each act; Seal records
> `done`. The steps and the definition of done are identical; only who runs each changes.

## Rules

- **One phase per execution.** After that phase's compact + commit, **stop**: the driver or a human
  starts the next phase in a fresh window.
- **Never consolidate unattended.** When every card is `done`, the next action is
  `/junji consolidate`: stop there. Consolidate deletes `.koi/run/`, so it runs only when a human
  (or an explicit `/junji consolidate` invocation) asks for it. Adding more work after that is
  `/junji iterate`, not this file.
- Keep `.koi/run/CONTEXT.md` and this file stable; churn lives on the board, in `NOTES.md` and in
  `.koi/run/phases/`. When a locked decision does change CONTEXT, read `.koi/run/CONTEXT.md` first
  and replace a span copied from that read, whitespace included.
- Follow the repo's code style and commit conventions (see `.koi/run/CONTEXT.md`). Honor **Skills** Must
  rows for this act.
- Never weaken lint/test/typecheck or any sensor to pass. Fix root causes.
- Report what the gate actually says. If a metric is misleading, frame it honestly rather than shipping a
  flattering-but-wrong number.

## Report

When a human is reading (chat or TUI). Unattended: still no bloat in chat; Outcome + carry-forward on
disk stay self-contained.

1. First line: `Phase N of M — <title>`. Then `Next action: /junji next` (or `/junji consolidate`).
   When pointing at consolidate, also name `/junji iterate <request>` as the way to add more work.
2. The win or the ask, in one concrete line (gate green/red; what now works).
3. If gated or halted: cause + what the human must do.
4. No preamble, no recap of the seven steps, no "let me know".

## Definition of done (per phase)

The phase's Acceptance checklist is all checked AND every command in
`.koi/run/CONTEXT.md › Verification bar` exits 0 AND the change is committed per the standing overrides.

## Definition of done (whole effort)

Every card is `done`, the full corpus passes the verification bar, and `consolidate` has collapsed
`.koi/run/` into the single deliverable spec (per `.koi/run/CONTEXT.md › Deliverable spec model`). Any
gated terminal phase runs only on explicit human go-ahead.

## Phase-plan template

See `.koi/run/phases/`: each plan follows `phase-plan.template.md`: Outcome · Goal & scope (in /
**Explicitly out**) · Port from · Approach (numbered) · Risks & mitigations · Tests & parity gate ·
Acceptance checklist. Phase status lives on the card, not on the plan's `Status:` line.

## Optional handoff to Yokai

These repository files are sufficient for a driver; the Junji skill need not be installed on the
execution machine. Prepare CONTEXT (including runnable verification commands and standing directives),
METHOD, and a populated board with dependency order and human gates. Phase plans may already exist.
Run `yokai` to configure reusable settings, review and smoke-test its executable sensor gate, and
review phase assessments before choosing whether to start. Headless execution requires this preparation in advance. No raw-goal intake is implied.

Yokai keeps runtime settings and compact gate fingerprints in `.koi/yokai.yml`. A reviewed per-phase
tier and reason live on the card's `yokai` object; effort differences live in `.koi/run/yokai.yml`.
New or changed phase scope can be assessed through the helper or explicit CLI. A human-approved
assessment needs no second CLI approval or fingerprint. Junji alone does not require one. Approving
configuration, assessments or sensors does not approve gated phases. Standing directives bind
automation too.

Consolidation removes all of `.koi/run/`, including overrides, sessions, recovery and budget accounting.
The rest of `.koi/` survives. Existing customized METHOD/CONTEXT copies remain authoritative; adopt
new method text only by a reviewed merge of the template changes, preserving local directives.
