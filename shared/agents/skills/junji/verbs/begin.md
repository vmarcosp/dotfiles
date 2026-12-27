# Verb: `begin` — scaffold the working folder + survey the repo

Create the working folder and record observable facts from the repository. Leave strategy, verification requirements, and locked decisions for `plan`. Do not read the source document during `begin`.

You can run `begin` when `.koi/run/` is missing, contains a legacy setup stub, or already holds project state. Preserve an existing board and existing decisions as described below.

Chat like `references/chat.md`. Write CONTEXT as **reference** per `references/docs.md`. Do not author
the board, notes, or method templates by hand: copy them.

1. **Ensure `.koi/run/`.** Create `.koi/` and `.koi/run/` if absent. No executable installation,
   runtime settings, or sensor scripts are required. Leave all driver-owned files and existing
   sensors alone, including legacy configuration awaiting migration. Never regenerate an active effort.
2. **Copy, do not read, do not rewrite.** From this skill's `templates/` (sibling of `verbs/`), copy
   into `.koi/run/` (never the repo root or `.koi/` root). Use a filesystem copy (`cp`). Do **not**
   Read the method, board, or notes templates into this context. Do not substitute a project
   name. Do not edit the copies.
   - If `.koi/run/METHOD.md` is absent: `METHOD.template.md` → `.koi/run/METHOD.md`.
   - Copy `BOARD.template.json` → `.koi/run/BOARD.json` and `NOTES.template.md` → `.koi/run/NOTES.md`,
     each only when missing. An existing `BACKLOG.md` is a legacy run: copy neither file and leave
     it as it is (`references/legacy-backlog.md`).
   - If `.koi/run/CONTEXT.md` is missing, or is an untouched legacy `koi init` stub (the title line is
     exactly `# junji — not scaffolded yet` and the file has no project customizations): replace the
     whole file by copying `CONTEXT.template.md` → `.koi/run/CONTEXT.md` (`cp`). That stub is not the
     skeleton. If CONTEXT is already a real skeleton, do **not** recopy it and do **not** search for
     the stub title.
   - Create `.koi/run/phases/` if absent.
   (The `plan` verb creates the project plan.)
3. **Survey the repo and fill only the *observable* `.koi/run/CONTEXT.md` sections**: facts you can read
   off the codebase without choosing a strategy. Edit per `references/docs.md` › Editing
   `.koi/run/CONTEXT.md`: each section starts as a `<…>` placeholder the read shows. Leave every
   `<…>` that encodes a *decision* for `plan`. If this is a re-run of an already-begun CONTEXT, refresh observable sections
   only: do not wipe locked decisions, the verification bar, standing overrides, or Design contract.
   - **What this is**: one-line orientation (name, language, what the repo appears to do).
   - **Language**: raw candidate terms from the code (core entities, types, recurring names), **marked as
     guesses**. Don't canonicalize: that is grilling's job (`plan`/`grill`).
   - **File map**: source dirs/files that exist and obvious boundaries; mark guesses.
   - **Toolchain**: detected build / test / lint commands under `## Toolchain` (raw material for
     `plan`: do *not* set the bar).
   - **Deliverable spec model**: detect host convention: scan `specs/`, `docs/adr/`, `rfcs/`, note any
     authoring skill (`specification`, `rfc-writer`, `prd-writer`). Record what you **found**; `plan` pins it.
   - **Skills (Skill scout).** Facts only: copy what the repo already says; do not invent Must rows.
     1. **Catalog.** Walk the project skill directories (such as `.agents/skills/`, `.claude/skills/`,
        `.codex/skills/`, `.cursor/skills/`, `skills/`) for
        `SKILL.md`. Skip folders named `junji` or `yokai`. Record repo-root-relative path, YAML `name`,
        one line from `description`.
     2. **Must.** Read project docs that exist: `AGENTS.md`, `CLAUDE.md`, `DESIGN.md`, `PRODUCT.md`,
        `.cursor/rules` (and `*.mdc` under that folder). Extract skill names the docs tell agents to
        follow, plus any *when* clause as written. Resolve each name to a catalog path (folder or YAML
        name, case-insensitive). Unresolved names: keep the name, `path: unresolved`, mark **guess**.
     3. **Roles.** Map as the docs state. If they only imply the work, guess and mark **guess**:
        implementation / "when writing code" → `next` + `coder`; review / critique of diffs → `judge`;
        visual / UI / frontend design → `design`; commit / seal hygiene → `seal`; planning the phase
        file → `plan`. Do not assign triage/repair unless a doc names a recovery skill. Do not bind
        to phase numbers (the list does not exist yet).
     4. **Available.** Catalog entries not in Must. Coder/judge/seal will not load these.
     5. Write `CONTEXT.md › Skills` (Must, Available, By role). Empty Must / none-per-role is normal.

   On a first fill, leave **Verification bar**, **Locked decisions**, and **Standing overrides** as the
   template left them. Done when each observable section above (What this is, Language, File map,
   Toolchain, Deliverable spec model, Skills) holds what the repo shows or an explicit "not found" /
   `none`, with no template placeholder left in it.
4. **Stop.** First line: `Next action: /junji plan`. Then what you copied and surveyed. **Decide nothing.**
