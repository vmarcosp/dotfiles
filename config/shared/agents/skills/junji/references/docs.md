# Document types

How Junji writes working-folder documents. Types are **fixed by the method**, not chosen per
project. Grilling settles content; this file settles shape. No outline-approval step. Junji does
not generate tutorials. The `brief` verb is not a document type: it writes no file. `goal` writes no file either.

Templates carry a one-line purpose; this file is the writing SSOT.

PLAN can be HTML or Markdown. Board cards carry the phase scope, and `NOTES.md` holds the carry-forward decisions.

## Types

| File | Type | Reader | Purpose |
|---|---|---|---|
| `PLAN.md` or `PLAN.html` | explanation | human | Why this approach. Argument + rejected alternatives. |
| `CONTEXT.md` | reference | fresh window | Binding facts a window obeys. No rationale. Includes Skills. |
| `BOARD.json` | reference | fresh window | Next action and ordered phase cards. |
| `NOTES.md` | reference | fresh window | Carry-forward decisions. |
| `DESIGN.md` | reference | window shipping UI | Binding visual / experiential tokens and rules. |
| research / design notes | reference | `plan` / `grill` / `design` / `iterate` | Cited findings. Claims only. |
| review note | reference | human / `refine` / next `review` round | One PR review round: base, diff, findings with `file:line` and severity, verdict, what was scheduled. |
| `METHOD.md` | how-to | `next` window | Recipe for one phase. Byte-copied by `begin`; never rewritten per project. |
| phase plan | how-to | Build loop / `iterate` | Contract for one slice: in/out, numbered approach, gate. |
| consolidate deliverable | host outline | later human | Follow CONTEXT › Deliverable spec model verbatim. Narrative default: explanation + locked facts, not a changelog. |

## Writing rules

1. **One purpose per file.** Explanation does not tell a window how to execute. Reference does not
   argue. How-to does not narrate history.
2. **Simple and checkable.** Short paragraphs or bullets. A later reader should be able to obey or
   reject a sentence without inferring.
3. **PLAN vs CONTEXT.** Rationale lives in PLAN. CONTEXT locked decisions are **fact-only**: the
   decision, not why. CONTEXT wins for execution; PLAN wins for the why.
4. **Notes are claims.** Research and design notes: what the source says, with a citation. No
   "so we should…". A review note's finding names its fix in one clause; the fix itself is a phase.
5. **Phase plan is a contract.** Goal, Explicitly out, checklists stay. Approach is a **numbered
   recipe**, not an essay, not a tutorial.
6. **Consolidate is documentation.** Map Outcomes + locked decisions into the host outline. Drop
   risks that didn't fire, scaffolding, acceptance checklists. If no model is recorded, write
   what the system is + locked facts + a short phase story.

Do not mix execution facts into PLAN. Do not mix rationale into CONTEXT.

## Editing `.koi/run/CONTEXT.md`

`begin` copies `templates/CONTEXT.template.md` onto `.koi/run/CONTEXT.md`. Every later edit changes
that copy, and this is the one rule for it:

1. Read `.koi/run/CONTEXT.md` immediately before the edit.
2. Take the text to replace from that read: one contiguous span, whitespace and indentation
   included. A section a verb has not filled yet still shows its `<…>` placeholder; a filled
   section shows what the last edit wrote.

The read is the only source of the old text. The template in this skill, an example in a verb, and
the koi repository's own glossaries (`docs/junji/CONTEXT.md`, `crates/yokai/CONTEXT.md`) are other
files: their text is not in the run file.

## Examples

**PLAN (explanation)**

Bad:
```
## Chosen approach
We will implement this in phases. First we scaffold, then we code, then we test.
See CONTEXT for the file map.
```

Good:
```
## Chosen approach
Keep the old parser on the read path until P4; new parser writes a parallel tree. We rejected a
big-bang cutover because rollback would mean restoring a deleted module.
```

**CONTEXT (reference)**

Bad:
```
- **Parser:** use a parallel tree — we picked this because rollback is easier than a cutover,
  and the team has been burned by flag-flip migrations before.
```

Good:
```
- **Parser:** old parser stays on the read path until P4; new parser writes a parallel tree.
```

**Board card (reference)**

Bad:
```
We had a productive session. The next thing we should probably think about is refining, unless
you'd rather grill more.
```

Good:
```
{ "id": "P0", "title": "Port CLI entrypoint", "status": "todo",
  "description": "Mirror `src/cli.rs`. Gate: language + repo sensors." }
```

**DESIGN (reference)**

Bad:
```
## Atmosphere
The UI should feel modern, clean, and delightful, evoking trust and craft.
```

Good:
```
## Atmosphere
Yoru hour. Lacquer panels on iron ground. No drop shadows; atmosphere from color, not elevation.
```

**Findings note (research or design)**

Bad:
```
## Findings
The docs suggest we should probably use the v2 API, which means our plan ought to drop v1.
```

Good:
```
## Findings
v2 is the only documented write path; v1 write endpoints return 410 (source: API reference §4.2).

## Sources
- `https://…/api#v2` — v1 writes are gone; v2 is required.
```

**METHOD (how-to)**

Bad:
```
When you do the next task, keep in mind the philosophy of disposable windows and try to be
faithful to the spirit of the plan.
```

Good: the numbered 1-7 protocol already in the template: load, research, write the phase plan,
implement, verify, compact, commit. One action per step.

**Phase plan (how-to contract)**

Bad:
```
## Approach
We'll generally follow existing patterns and keep things idiomatic while porting this slice.
```

Good:
```
## Approach
1. Read `src/auth.ts` lines 40–90 (the session cookie path)
2. Mirror the cookie name + expiry into `internal/auth/session.go`
3. Add a table-test for missing/expired cookie
```

**Consolidate (host outline / narrative default)**

Bad:
```
## Phase 0
Created the folder. Had some issues with the linter. Fixed them. Checklist all green.

## Phase 1
…
```

Good:
```
## What this is
A parallel parser behind the old read path until cutover.

## Locked decisions
- Old parser stays on reads until P4.
```
