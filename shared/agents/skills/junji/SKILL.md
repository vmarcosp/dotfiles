---
name: junji
description: >-
  junji — long multi-session engineering projects (ports, migrations, large refactors, greenfield)
  driven from an on-disk working folder (.koi/run/) with durable project home at .koi/. Twelve verbs:
  begin, research, design, plan, grill, brief, refine, next, goal, review, iterate, consolidate. Use when
  the user wants a phased/junji project, says "do the next task", or invokes /junji (optionally with a verb).
license: MIT
user-invocable: true
metadata:
  author: matheusps
  # x-release-please-start-version
  version: "1.0.0-alpha.9"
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

## Resolve the run files before every verb

Use the project plan that exists (`PLAN.md` or `PLAN.html`). An HTML plan has the same sections and authority. Read and edit its article directly. Each run has one plan.

New runs use `BOARD.json` and `NOTES.md`. In the method and verb recipes below, references to BACKLOG describe the following operations. Apply this mapping throughout the run, including in a fresh session:

| Backlog operation | JSON-board run |
| --- | --- |
| Read or set Next action | Read or update the command string in `nextAction`. |
| Read, append, reorder or compact phase headings and bodies | Use the ordered `tasks` array. A card has `id`, `title`, `status` (without brackets), and `description` (the entire original body). Preserve IDs when moving cards and keep all existing fields. |
| Mark a phase gated | Set `gated: true` on the card. Record human authorization separately under the existing run rules. |
| Read or update Carry-forward decisions | Read or edit the existing Markdown text in `NOTES.md`. |
| Inspect or advance progress | `koi board status` shows the next action, progress and selected card. `koi board move` takes one step (`--outcome "<summary>"` from sealing, `--allow-gated` only with recorded authorization). Both read `.koi/run/BOARD.json` from the repo root; `--board <path>` goes before the subcommand. See **Requires koi** when `koi` is missing. |

Optional `task.yokai` belongs to the driver. Preserve it during every Junji edit. Existing runs with only `BACKLOG.md` keep using the Markdown recipes and their original carry-forward section. If both board formats or both plan formats exist, surface the conflict before writing. Never initialize another format over active work.

## Requires koi

Junji's board tool is the `koi` CLI. Before the first board operation of a session (including
`begin`), run `koi --version`. If the command is not found, **stop** and ask the user to install koi,
showing exactly:

<!-- x-release-please-start-version -->
```bash
curl --proto '=https' --tlsv1.2 -LsSf https://github.com/getkoi/koi/releases/download/v1.0.0-alpha.9/koi-installer.sh | sh
koi setup
```
<!-- x-release-please-end -->

Wait for the user to confirm, then re-run `koi --version` and continue. Edit `BOARD.json` card fields
by hand only when the user explicitly declines to install koi; say that you are doing so, make the
same targeted edits `koi board move` would make, and preserve every other field. Never install koi
yourself, never treat silence as declining, and never fall back without asking. Legacy runs with only
`BACKLOG.md` need no CLI.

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

**Paths are always repo-root-relative.** Never create `phases/`, `PLAN.md`, `CONTEXT.md`, `BACKLOG.md`, or
`METHOD.md` at the repo root or at `.koi/` root. Correct: `.koi/run/phases/phase-00-….md`.

Junji owns working documents and runnable verification commands in CONTEXT. It may reuse existing
sensors but ordinary planning never requires creating them. Optional Yokai owns its settings, reviewed
sensor gate, session logs, Build feedback and recovery artifacts. The skill does not read its settings.
The handoff is through these repository files; Yokai does not require the Junji skill to be installed.

**PLAN vs CONTEXT.** PLAN is explanation (why). CONTEXT is reference (binding facts). Rationale in PLAN,
fact-only lock in CONTEXT. **CONTEXT wins for execution, PLAN wins for rationale.** A `next` window
reads `.koi/run/CONTEXT.md`, never needs PLAN. When present, `.koi/run/DESIGN.md` is the binding visual
contract (CONTEXT › Design contract points at it). Writing rules: `references/docs.md`.

Scaffolds live in this skill's `templates/` folder. Legacy Markdown heading syntax:
`[todo] · [planning] · [building] · [sealing] · [done]`. A phase that must not auto-run is prefixed `[gated]`.
Ordinary headings need only status, phase ID and title. Preserve a legacy tier tag when present.
A status rewrite drops leftover `[plain]` / `[swarm]`. Yokai's execution choices belong in its effort
configuration, not ordinary headings.

Two senses of "compact":
- **Context compaction** (`/compact`): keep ONE long human session alive. A fresh window per phase makes it unnecessary.
- **Backlog compaction**: compact finished card descriptions (or legacy backlog entries) into short verified outcomes: done by `next` every phase. **Always do this.**

## Chat

How you speak to a human. Full contract: `references/chat.md`. `next` windows that only have
METHOD follow its **Report** subsection.

- First line: position + next action (`Next action: /junji <verb>`; in `next` also `Phase N of M — title`;
  in `brief` also `N of M landed`).
- Number multi-step work. Chat lists cap at 5; more → must-now vs later.
- When something landed, one concrete win (what works, or the gate result).
- Tangents last. Errors are cause + fix.
- No preamble, recap, or closing pleasantries. Time estimates only when a human is waiting: never on phases.
- Grill: whole frontier, numbered, recommended answers. If a round would exceed ~5, ADR-worthy first.
  Full explain when asked; confirm destructive work; halt on a red gate. Do not collapse grill to one question.
- Brief: first line `N of M landed. Next action:`; then Shipped / Use · Check / Watch in plain language.
  Writes nothing. Full shape: `references/chat.md` › Brief.

## Documents

Types are fixed. Full rules: `references/docs.md`.

| File | Type |
|---|---|
| `PLAN.md` or `PLAN.html` | explanation (why) |
| `CONTEXT.md`, `BOARD.json`, `NOTES.md`, legacy `BACKLOG.md`, `DESIGN.md`, research/design/review notes | reference (facts) |
| `METHOD.md`, phase plan | how-to |
| consolidate deliverable | host outline; default = explanation + locked facts, not a changelog |

## Verbs

| Verb | Description | Reference |
|---|---|---|
| `begin` | Copy METHOD/BOARD/NOTES templates; survey repo into CONTEXT (facts only; Skill scout) | [verbs/begin.md](verbs/begin.md) |
| `research` | Optional primary-source notes under `researches/` (does not advance Next action) | [verbs/research.md](verbs/research.md) |
| `design` | Optional visual / experiential contract → `DESIGN.md`; follows Skills for `design` | [verbs/design.md](verbs/design.md) |
| `plan` | Reason + grill → PLAN.md or PLAN.html, verification bar, CONTEXT | [verbs/plan.md](verbs/plan.md) |
| `grill` | Extra grilling pass on demand (does not advance Next action) | [verbs/grill.md](verbs/grill.md) |
| `brief` | Chat-only product briefing from `[done]` phases (does not advance Next action) | [verbs/brief.md](verbs/brief.md) |
| `refine` | Decompose / reshape the phase list in the active board | [verbs/refine.md](verbs/refine.md) |
| `next` | Run one phase end to end (`--subagent` delegates it) | [verbs/next.md](verbs/next.md) |
| `goal` | On demand: a harness goal runs `next --subagent` one phase at a time; `--review` alternates it with `review` (does not advance Next action) | [verbs/goal.md](verbs/goal.md) |
| `review` | On demand: review the PR diff against base + spec → `reviews/review-NN.md`; Critical/Required become fix phases (`--subagent` delegates it) | [verbs/review.md](verbs/review.md) |
| `iterate` | After all phases `[done]`, grill a delta and append already-specced phases | [verbs/iterate.md](verbs/iterate.md) |
| `consolidate` | Collapse `.koi/run/` into one repo-native deliverable | [verbs/consolidate.md](verbs/consolidate.md) |

Driver loop / harnesses / recovery (not a verb): [references/autonomous-driver.md](references/autonomous-driver.md).

## Dispatch

Parse the first argument as the verb (table above). Tokens after the verb are **verb options**: `--name`,
no value, except `goal`'s `--until` and `review`'s `--base`, which take the next token. `--until=p4`
and `--base=main` are unknown options. The verb reference defines which options exist. An unknown
option, a repeated option, or `--until` / `--base` with no value stops the verb and names the token;
do not run the steps. "Do the next task" is bare `next` (no options). `next` defines `--subagent`.
`plan` accepts `--html` at creation. `goal` defines `--until`, `--allow-gated`, and `--review`. `review` defines `--base` and `--subagent`.
- No verb and `.koi/run/` is absent, or holds only an `init` stub (neither BOARD.json nor BACKLOG.md exists) → **`begin`**.
- No verb but the user said "do the next task" (or similar) → **`next`**.
- No verb otherwise → read the active board’s next action and run (or confirm) the verb it names.
  That pointer advances `begin → plan → refine → next … → (iterate → next …)* → consolidate`
  (`research`, `design`, `grill`, `brief`, and `goal` never move it; `iterate` never occupies it and moves it only
  `consolidate → next`; `review` never occupies it and sets it to `next` only on Request changes).
- Ambiguous → ask which verb in one line, listing the twelve.

Then **read that verb's reference and follow it.**

The working folder is always `.koi/run/` at the repo root. `begin` needs `koi` (see **Requires koi**) but not Yokai, is idempotent, and never touches Yokai settings or existing sensors.

## Rules

- Stages don't collapse: `begin` scaffolds METHOD, BOARD, and NOTES then surveys (facts only, including Skill scout into
  `CONTEXT.md › Skills`), optional `research` gathers cited notes, optional `design` synthesizes the
  visual contract (follows Skills for `design`), `plan`/`grill` think, `refine` shapes the phase list,
  `next` executes one phase (Must skills whose *when* matches; `--subagent` delegates that phase to one
  isolated child), optional `goal` asks the harness for a long-running goal that repeats that child and
  does not run phases in this window, optional `review` reads the PR diff against base and spec and
  schedules Critical/Required findings as ordinary fix phases (never product code, never `FEEDBACK.md`),
  `iterate` grills a post-execution delta onto the backlog, optional
  `brief` returns a chat-only product briefing (writes nothing). The Next-action pointer tracks where you are.
- One phase per `next`. Never start the following phase.
- The project plan, `CONTEXT.md`, and `METHOD.md` are stable (PLAN/CONTEXT move only when a decision
  changes); progress lives in the active board, carry-forward notes and `phases/`. Never create those files at the repo root
  or `.koi/` root.
- The verification gate is sacred: never weakened to pass.
- Encode human gates and honest verification results. Importing a plan or configuring a driver
  does not approve gated actions.
- Honor standing overrides in `.koi/run/CONTEXT.md` verbatim (branch, push policy, scope boundaries).
- To edit `.koi/run/CONTEXT.md`, read that file and replace a span copied from the read, including
  whitespace and indentation. A `context-file` block shows a fresh-template span. A fence inside a
  list is indented with that list; that indent is not in the file, so pasting the fence body as the
  old text misses. Copy the span from the read, and use the block only while the read still shows it.
  `skills/junji/CONTEXT.md` and `crates/yokai/CONTEXT.md` are separate documents.
- When `.koi/run/DESIGN.md` exists, human-facing work must obey it (same weight as Locked decisions).
- Honor `CONTEXT.md › Skills` Must rows for the current role (*when* matching). Do not load Available
  on `next` / coder / judge / seal. In-repo `SKILL.md` only: never user-global plugins.
- Chat like `references/chat.md`. Write working-folder files per `references/docs.md`.
