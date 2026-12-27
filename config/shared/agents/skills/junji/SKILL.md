---
name: junji
description: >-
  Junji: run a long multi-session engineering project (port, migration, large refactor, greenfield)
  phase by phase from an on-disk working folder, .koi/run/. Use when the user wants a phased
  project, says "do the next task", or invokes /junji (optionally with a verb).
license: MIT
user-invocable: true
metadata:
  author: matheusps
  # x-release-please-start-version
  version: "1.0.0-alpha.14"
  # x-release-please-end
---

# Junji execution

Run a long, decomposable project across many context windows. Junji is a free method skill: install it
with `koi setup` and start with `/junji begin`. It needs the `koi` CLI for board operations (see
**Requires koi**); Yokai and its settings stay optional. The method rests on one idea:

> **The filesystem is the durable memory. The context window is a disposable cache.**

Every decision, plan, learned fact, and the current position live in versioned run files under
`.koi/run/`. A window can be thrown away and rebuilt by re-reading that folder. An autonomous driver
can spawn a fresh process per phase: see `references/autonomous-driver.md`.

## Run files

Position lives on the **board**, `.koi/run/BOARD.json`:

- `nextAction`: the command to run next.
- `tasks`: the ordered phase **cards**. A card has `id` (`P0`, `P1`, …), `title`, `status` (`todo` →
  `planning` → `building` → `sealing` → `done`), `description` (the phase's scope, then its verified
  outcome) and optional `gated: true` for a phase that waits for a human. Keep every other field of
  a card as it is, including `yokai`, which belongs to the driver.

`koi board status` prints the next action, progress and the **current card**: the one card in
`planning` / `building` / `sealing`, else the first `todo`. `koi board move` advances the current
card one status per call (`--outcome "<summary>"` on the move to `done`, `--allow-gated` only with
recorded human authorization). Both read `.koi/run/BOARD.json` from the repo root; `--board <path>`
goes before the subcommand. Every other board edit (`nextAction`, adding or reshaping cards) is a
direct edit of the JSON.

Carry-forward decisions live in `.koi/run/NOTES.md`. Each run has one project plan, `PLAN.md` or
`PLAN.html`: use the one that exists; an HTML plan has the same sections and authority, and you
edit its article directly.

**Legacy run.** `.koi/run/BACKLOG.md` with no `BOARD.json`: read `references/legacy-backlog.md`
before running any verb. Both board formats, or both plan formats, in one run is a conflict:
surface it before writing.

## Requires koi

Junji's board tool is the `koi` CLI. Before the first board operation of a session (including
`begin`), run `koi --version`. If the command is not found, **stop** and ask the user to install koi,
showing exactly:

<!-- x-release-please-start-version -->
```bash
curl --proto '=https' --tlsv1.2 -LsSf https://github.com/getkoi/koi/releases/download/v1.0.0-alpha.14/koi-installer.sh | sh
koi setup
```
<!-- x-release-please-end -->

Wait for the user to confirm, then re-run `koi --version` and continue. Edit `BOARD.json` card fields
by hand only when the user explicitly declines to install koi; say that you are doing so, make the
same targeted edits `koi board move` would make, and preserve every other field. Never install koi
yourself, never treat silence as declining, and never fall back without asking.

## Project home and working folder

```
.koi/                    # project home — survives consolidate
  sensors/?                # optional for Junji; reviewed executable gate for Yokai
  yokai.yml?               # durable Yokai settings, sandbox and gate fingerprints (not read by Junji)
  sandbox-setup.sh?        # optional repo hook (runs once per sandbox)
  run/                     # working folder — consolidate deletes ONLY this
    yokai.yml?             # Yokai effort differences (legacy runs also store phase assessments here) (optional for Junji)
    CONTEXT.md             STABLE — reference: orientation, locked facts, Skills, bar, file map, overrides
    PLAN.md or PLAN.html   STRATEGY — explanation: why, argument, decisions+rationale
    DESIGN.md?             OPTIONAL — reference: binding visual / experiential contract
    METHOD.md              STABLE — how-to: per-phase protocol (byte-copied by begin, never rewritten)
    BOARD.json              LIVING — next action and ordered phase cards
    NOTES.md                LIVING — carry-forward decisions
    phases/                APPEND — how-to contract per phase (phase-00-*.md, …), Outcome on completion
    researches/            OPTIONAL — reference notes from the research verb (NN-<slug>.md)
    designs/               OPTIONAL — reference notes from the design verb (NN-<slug>.md)
    reviews/               OPTIONAL — reference notes from the review verb (review-NN.md)
    ledger.jsonl sessions.jsonl …   # driver audit (auto-created)
```

`.koi/` is **git-committed** project home: one junji project per repo. Skill markdown and driver run
prefs live under `.koi/run/`; optional sensors and durable Yokai settings survive at `.koi/` root. `consolidate` writes the
deliverable to the repo's native spec home and removes **only** `.koi/run/`.

**Every run file lives under `.koi/run/`, from the repo root**: `.koi/run/phases/phase-00-….md`,
`.koi/run/PLAN.md`. The repo root and `.koi/` root hold none of them.

Junji owns working documents and runnable verification commands in CONTEXT. It may reuse existing
sensors but ordinary planning never requires creating them. Optional Yokai owns its settings, reviewed
sensor gate, session logs, Build feedback and recovery artifacts. The skill does not read its settings.
The handoff is through these repository files; Yokai does not require the Junji skill to be installed.

**PLAN vs CONTEXT.** PLAN is explanation (why). CONTEXT is reference (binding facts). Rationale in PLAN,
fact-only lock in CONTEXT. **CONTEXT wins for execution, PLAN wins for rationale.** A `next` window
reads `.koi/run/CONTEXT.md`, never needs PLAN. When present, `.koi/run/DESIGN.md` is the binding visual
contract (CONTEXT › Design contract points at it). Writing rules: `references/docs.md`.

Scaffolds live in this skill's `templates/` folder.

Two senses of "compact":
- **Context compaction** (`/compact`): keep ONE long human session alive. A fresh window per phase makes it unnecessary.
- **Card compaction**: replace a finished card's description with its short verified outcome: done by `next` every phase. **Always do this.**

## Chat and documents

- **Chat.** Before the first message to a human, read `references/chat.md`. Its core: the first
  line is position + next action (`Next action: /junji <verb>`), then the win or the ask. `next`
  windows that only have METHOD follow its **Report** subsection, the same contract.
- **Documents.** Before writing a working-folder file, read `references/docs.md`. Each file has
  one fixed type: explanation (PLAN), reference (CONTEXT, the board, notes), or how-to (METHOD,
  phase plans).

## Verbs

| Verb | Description | Reference |
|---|---|---|
| `begin` | Copy METHOD/BOARD/NOTES templates; survey repo into CONTEXT (facts only; Skill scout) | [verbs/begin.md](verbs/begin.md) |
| `research` | Optional primary-source notes under `researches/` (does not advance Next action) | [verbs/research.md](verbs/research.md) |
| `design` | Optional visual / experiential contract → `DESIGN.md`; follows Skills for `design` | [verbs/design.md](verbs/design.md) |
| `plan` | Reason + grill → PLAN.md or PLAN.html, verification bar, CONTEXT | [verbs/plan.md](verbs/plan.md) |
| `grill` | Extra grilling pass on demand (does not advance Next action) | [verbs/grill.md](verbs/grill.md) |
| `brief` | Chat-only product briefing from `done` phases (does not advance Next action) | [verbs/brief.md](verbs/brief.md) |
| `refine` | Decompose / reshape the phase cards on the board | [verbs/refine.md](verbs/refine.md) |
| `next` | Run one phase end to end (`--subagent` delegates it) | [verbs/next.md](verbs/next.md) |
| `goal` | On demand: a harness goal runs `next --subagent` one phase at a time; `--review` alternates it with `review` (does not advance Next action) | [verbs/goal.md](verbs/goal.md) |
| `review` | On demand: review the PR diff against base + spec → `reviews/review-NN.md`; Critical/Required become fix phases (`--subagent` delegates it) | [verbs/review.md](verbs/review.md) |
| `iterate` | After all phases `done`, grill a delta and append already-specced phases | [verbs/iterate.md](verbs/iterate.md) |
| `consolidate` | Collapse `.koi/run/` into one repo-native deliverable | [verbs/consolidate.md](verbs/consolidate.md) |

Driver loop / harnesses / recovery (not a verb): [references/autonomous-driver.md](references/autonomous-driver.md).

## Dispatch

Parse the first argument as the verb (table above).

- No verb and `.koi/run/` is absent, or holds no board yet → **`begin`**.
- No verb but the user said "do the next task" (or similar) → **`next`**, with no options.
- No verb otherwise → read the board's `nextAction` and run (or confirm) the verb it names.
  That pointer advances `begin → plan → refine → next … → (iterate → next …)* → consolidate`.
  `research`, `design`, `grill`, `brief` and `goal` leave it alone; `iterate` and `review` set it
  to `/junji next` when they append phases.
- Ambiguous → ask which verb in one line, listing the twelve.

**Options.** Tokens after the verb are verb options, and each verb reference lists its own. An
option is `--name` with no value; only `goal --until <phase>` and `review --base <ref>` take the
next token as their value. Stop the verb and name the token, before running any step, on: an
option the verb does not list, a repeated option, the `=` form (`--until=p4`, `--base=main`), or
`--until` / `--base` with no value.

Then **read that verb's reference and follow it.**

`begin` needs `koi` (see **Requires koi**) but not Yokai, is idempotent, and leaves Yokai settings
and existing sensors as they are.

## Rules

- Stages stay separate: each verb does its own stage (table above) and stops. The next-action
  pointer tracks where you are.
- One phase per `next`. The following phase belongs to the next window.
- The project plan, `CONTEXT.md`, and `METHOD.md` are stable (PLAN/CONTEXT move only when a decision
  changes); progress lives on the board, in `NOTES.md` and in `phases/`.
- The verification gate is sacred: never weakened to pass.
- Encode human gates and honest verification results. Importing a plan or configuring a driver
  does not approve gated actions.
- Honor standing overrides in `.koi/run/CONTEXT.md` verbatim (branch, push policy, scope boundaries).
- Edit `.koi/run/CONTEXT.md` per `references/docs.md` › Editing `.koi/run/CONTEXT.md`: read the
  file, then replace a span copied from that read.
- When `.koi/run/DESIGN.md` exists, human-facing work must obey it (same weight as Locked decisions).
- Honor `CONTEXT.md › Skills` Must rows for the current role (*when* matching). On `next` / coder /
  judge / seal, Must rows are the only skills loaded, and they are in-repo `SKILL.md` files.
