# Verb: `refine` — decompose the plan into phases, then reshape

Two modes, one verb. Re-plan without touching code. Chat like `references/chat.md`.
Write the cards as **reference** per `references/docs.md`.

**First run: decompose.** Read the project plan and `.koi/run/CONTEXT.md` and turn the plan into
ordered cards in `.koi/run/BOARD.json`:

1. Break the work into coherent, independently-verifiable phases. Order dependencies before
   dependents; record `depends_on` in the description wherever it is not obvious.
2. Set `gated: true` on irreversible, destructive, or human-decision phases. Importing or refining
   a plan does not authorize these actions. Preserve standing directives.
3. Write one card per phase: `id` (`P0`, `P1`, … in order), `title`, `status: "todo"`, and a
   `description` holding the goal, source files, what to read and the acceptance checks. Execution
   choices (model tier) belong to Yokai, under the card's `yokai` object: leave them to it.
4. Set `nextAction` to `/junji next`.

```json
{
  "nextAction": "/junji next",
  "tasks": [
    { "id": "P0", "title": "First real slice", "status": "todo",
      "description": "Goal. Source files. What to read. Acceptance checks." },
    { "id": "P1", "title": "Follow-up slice", "status": "todo",
      "description": "depends_on: P0. …" },
    { "id": "P2", "title": "Irreversible step", "status": "todo", "gated": true,
      "description": "GATED: explicit human go-ahead. depends_on: P1. …" }
  ]
}
```

Done when every part of the plan's approach maps to a card, and each card can be verified on its own.

**Later runs: reshape.** While any phase is unfinished, split unrelated work, merge slices too
small to verify alone, and reorder dependencies. Preserve completed cards, user content and every
existing card field. If a locked decision changes, record the directive in CONTEXT, mirror its
rationale in PLAN, and re-scope affected phases. Keep existing ids: runtime settings refer to
them, so flag any id change that cannot be avoided for Yokai configuration review.

**All phases done:** point to `/junji iterate <request>`; `refine` appends no work then.

Keep edits to the board, with CONTEXT/PLAN only for changed decisions. Write no product code and
no phase plans. Report `Next action: /junji next`, the decomposition result, and a numbered phase
list (chat cap 5; full list on the board). No runtime configuration or sensor scripts are required.
