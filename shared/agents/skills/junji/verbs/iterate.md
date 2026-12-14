# Verb: `iterate` — grill a post-execution delta onto the board

After every phase is `done`, add more work without consolidating. **Markdown only: write no product code.**
One call may append N independently-verifiable phases; the grilling *is* the plan (the exploration writes
the phase how-to contracts). Execution is `/junji next` or yokai.

Chat like `references/chat.md`. Write phase plans as **how-to contracts** and cards as **reference**
per `references/docs.md`. Crystallize locks like `verbs/grill.md`.

**Guard.** Stop unless all of these hold: name the miss and the verb to run instead:

- `.koi/run/PLAN.md` or `PLAN.html` exists (else `/junji plan`).
- The board has **at least one** card (else `/junji refine`).
- **Every** card is `done` (else `/junji next` / yokai). Serial: illegal while any phase is not done.
- The user named a request. Missing → ask what to iterate, one line, stop.

1. **Gather.** Read `.koi/run/CONTEXT.md` (including **Skills**), the project plan, the board and `NOTES.md`. If `.koi/run/researches/` exists, **read every research note**. If
   `.koi/run/DESIGN.md` exists (or `CONTEXT.md › Design contract` names it), **read it**. Skim the
   implemented code enough to name what the request would change.
1b. **Activate design when needed.** Same as **`verbs/plan.md` step 1b**: human-facing surface and no
   `DESIGN.md` → follow **`verbs/design.md`** (or instruct `/junji design …`) before locking surface
   decisions. Pure backend / library / non-UI work: skip entirely.
2. **Reason.** Form a position on the request *before* grilling: what changes, what stays out, a candidate
   slice list (count, boundaries, `depends_on`, gated). Done when every part of the request sits in
   a candidate slice or on the stays-out list.
3. **Grill.** Follow **`verbs/grill.md`**. The frontier includes the slice list (how many phases, each
   phase's in/out, `depends_on`, and gated). Do **not** write phase
   files or cards until the frontier is empty and the user confirms shared understanding.
4. **Crystallize.** Already happening during the grill. New terms → `.koi/run/CONTEXT.md › Language`.
   New locks → CONTEXT (fact) + `PLAN.md › Key decisions` (rationale), editing per
   `references/docs.md` › Editing `.koi/run/CONTEXT.md`. Do not rewrite PLAN's
   problem/approach unless the goal is reframed (standing override). Record bar changes in CONTEXT;
   Yokai must review its gate again before running. Visual locks → `.koi/run/DESIGN.md`.
5. **Write the cards.** Continue `P{max+1}` (yokai only parses `P<digits>`). For each settled phase:
   - Append a card: `id`, `title`, `status: "todo"`, `gated: true` when it waits for a human, and a
     `description` with the one-line goal, source files, and `depends_on` where it isn't obvious.
     Existing cards keep every field they have.
   - Write `.koi/run/phases/phase-NN-<slug>.md` from `templates/phase-plan.template.md`: full how-to
     contract (**Explicitly out**, numbered Approach). Pad NN to match siblings (usually two digits).
   Re-read the new cards for dependency order and human gates. Write **no product code**.
6. **Commit.** Conventional commit of the working-folder artifacts (PLAN / CONTEXT / board / new phase
   files, DESIGN if touched). Honor Standing overrides (e.g. commit locally, never push). No product tree.
7. **Advance the pointer & stop.** Set the board's `nextAction` to `/junji next`. First line:
   `Next action: /junji next`. Then the new phase goals (chat cap 5; full list on the board).
