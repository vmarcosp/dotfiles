# Verb: `plan` — turn the source into the project plan and define the bar

The thinking verb. Takes a source doc or rough idea and produces the strategy after a reasoning + grilling
pass. **Load-bearing decisions happen here.** Writes the selected project plan and fills `.koi/run/CONTEXT.md`.

Chat like `references/chat.md`. Write the project plan as **explanation** and `CONTEXT.md` as **reference**
(fact-only locks) per `references/docs.md`.

**Plan format.** On creation, `/junji plan` writes `PLAN.md`. With `--html`, use the installed `getkoi/html-artifact` skill to generate `PLAN.html` at step 6. If it is missing, report the dependency and its install command (`npx skills add getkoi/html-artifact --skill html-artifact`). Preserve the plan template’s sections, decisions, wording, order and repository links. Include a diagram when it clarifies the planned flow or a dependency. From the project root, pipe the skill’s content JSON into `node <junji-skill>/scripts/create-html-plan.cjs <html-artifact-skill>`. It calls the installed generator and writes the finished page directly to the run directory. Keep only the resulting HTML there. Once a plan exists, use its format on later calls and edit the article in place. Surface a conflicting explicit format request before writing. Answers in chat update the saved plan.

1. **Gather the source.** Read the RFC/ADR/PRD/idea the user points at; skim the target codebase enough to
   name what's changing and what it depends on. If `.koi/run/researches/` exists, **read every research
   note**: treat cited findings as factual context for the reasoning that follows (missing folder: skip).
   If `.koi/run/DESIGN.md` exists, **read it**: treat it as the binding visual / experiential contract for
   any human-facing surface (missing file: skip unless step 1b applies).
1b. **Activate design when needed.** If the work clearly includes a human-facing surface (web, mobile,
   desktop, TUI, docs UI) **and** `.koi/run/DESIGN.md` is missing, follow **`verbs/design.md`** now (or
   instruct the user to `/junji design …` with references) **before** locking surface-related decisions.
   Pure backend / library / non-UI work: skip entirely.
2. **Reason.** Work out the approach: major moving parts, how the new thing plugs in, what stays out. Form a
   position *before* grilling it. Done when you can state the approach in a few sentences and name
   each decision it rests on: those decisions are the grill's first frontier.
3. **Grill.** Follow **`verbs/grill.md`** (same method as the standalone `grill` verb: frontier rounds).
   Output: **locked decisions** plus a sharpened **`.koi/run/CONTEXT.md › Language`** glossary.
4. **Define the verification bar (load-bearing).** Objective, automatable gate that proves a phase correct
   (see CONTEXT template › Verification bar). Commands that exit 0: never a judgment call. Wire the
   project's real stack gates (fmt/lint/typecheck/tests); do not invent a bespoke growing assertion script.
   Record runnable commands, their working directory (normally repo root), and prerequisites in
   `.koi/run/CONTEXT.md › Verification bar`. `begin` may already have listed detected commands under
   `## Toolchain`; choose from those. Existing sensors may supply those commands; read them
   when relevant, but do not require, create, or overwrite scripts during ordinary planning.
5. **Pin the deliverable spec model.** Decide what `consolidate` will produce. Detect host convention
   (`specs/`, `docs/`, `rfcs/`, `adr/`, authoring skills). Propose to the user; if none, narrative default.
   Record in `.koi/run/CONTEXT.md › Deliverable spec model` **as data**: section outline inlined, native
   location, filename convention: so headless `consolidate` is deterministic.
6. **Write the selected plan** from `templates/PLAN.template.md` as **explanation**: problem/request,
   chosen approach, reasoning & alternatives, key decisions **with rationale**, success criteria. Do not
   put execution recipes here.
7. **Promote into `.koi/run/CONTEXT.md`**, editing per `references/docs.md` › Editing `.koi/run/CONTEXT.md`.
   Fill what `begin` left:
   orientation, **Language** (canonicalize begin's candidates: pick terms, `_Avoid_` aliases, resolve
   conflicts), locked decisions (**fact-only**: the decision, not why), verification bar, file map,
   deliverable spec model, standing overrides, code style. **Keep `CONTEXT.md › Skills`** from Skill
   scout unless grilling settled a different Must / role assignment (then edit Skills to match the
   lock). Done when no `<…>` placeholder is left in CONTEXT: it must be
   self-sufficient for execution.

   If the bar changes, record the actual required commands. Yokai must reconcile its executable gate
   through human review before unattended execution; Junji does not edit its configuration or receipt.
8. **Advance the pointer & stop.** Set the board's `nextAction` to `/junji refine`. First line:
   `Next action: /junji refine`. Then the runnable verification commands. **Do not
   decompose into phases: that's `refine`.**
