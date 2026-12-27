# Verb: `goal` — run runnable phases through one harness goal

On demand. This window runs no phase: it validates the options, asks the harness for its
long-running goal tool, hands it one **objective**, and stops. It writes nothing to CONTEXT, METHOD,
or the board, and leaves the board's `nextAction` as it is (same class as `brief`).

Distinct from the autonomous driver (`references/autonomous-driver.md`): no fresh process per phase,
no recovery, no cost ceiling.

Chat like `references/chat.md`. First line: `Next action:` as the board states it.

## Options

All three may be set, in any order.

- **`--until <phase>`**: the value is `4`, `p4`, or `P4`: the card id from refine, compared as an
  integer (`P10` is greater than `P4`). It is the id, not the 4th card and not `phase-04`. Inclusive.
- **`--allow-gated`**: pre-authorizes every gated phase in this goal run, subject to standing
  directives; same scope as `yokai --allow-gated`.
- **`--review`**: alternate draining phases with `/junji review --subagent`, for at most 3 review
  rounds.

## Protocol

1. **Read the board.** `koi board status`. No board → say so, point at `/junji begin`, stop. Two
   cards in flight → stop and tell the human to leave only one. Note the current card's id.
2. **Check `--until`.** Stop and name the token when its id is on no card, or the current card's id
   is already greater.
3. **Ask for the goal tool**, by capability rather than by a vendor tool name, and pass the
   objective below. If this harness has no such tool, stop and say so.
4. **Stop.** Every earlier stop leaves `.koi/run/` and the tree untouched and creates no goal.

## Objective

Compose one objective from the parts that apply.

- **Always.** Complete runnable phases one by one. For each: run `/junji next --subagent`, wait for
  the child's Report, then read the board again. On a halt (red gate, gated stop, missing subagent,
  child failure), stop the goal; a halted phase is reported, not retried. When no runnable phase
  remains, surface `/junji consolidate` and stop: `consolidate` and `iterate` are the human's to run.
- **With `--until`.** Name the card id as `P` plus the integer. Stop after that phase; cards with a
  greater id stay untouched.
- **With `--allow-gated`.** Include the sentence "This run pre-authorized gated phases." and pass
  it through every `/junji next --subagent`. Standing directives still apply. Without the option, a
  gated phase halts inside the child.
- **With `--review`.** When no runnable phase remains (or the `--until` cap is reached), run
  `/junji review --subagent` and wait for its Report: one review round. The review child needs no
  gated authorization.
  - **Approve** → stop. Surface `/junji consolidate` when no runnable phase remains, else the next
    action as the board states it.
  - **Request changes** → read the board again and drain the fix phases that review appended (they
    are runnable even when their ids exceed the `--until` cap; every other card above the cap stays
    untouched), then review again.
  - After the **third round**, stop whatever the verdict: report it and the ids left `todo`.
  - A review halt (dirty tree, unresolved base, missing subagent, child failure) stops the goal
    like any other halt.

  Without the option, the goal runs no review.
