---
name: deliberate
description: Get an independent second opinion before an unclear decision. Use for /deliberate quick, standard or council, when a workflow requires another opinion, or when the user asks to consult another model.
---

`/deliberate [quick|standard|council] [model=<model>]`. An opinion is worth something only if the
consultant cannot see which way you lean: write the brief as if you had not decided, then decide
yourself after reading the answer.

## Levels

```
            quick                     standard (default)             council
who         1 × medium tier           1 × high tier                 high + medium, independent:
                                                                     same brief, no cross-talk
brief       Situation, Options,       all five parts                 all five parts + "argue the
            Question (short)                                         strongest case against each option"
answer      ≤ 10 lines                ranked view, what would        two views; the orchestrator
                                      change it, what I missed       compares them
use for     reversible, cheap,        not obvious, medium impact     irreversible, touches the mandate,
            a sanity check            (a halt, a red gate, a fix)    scope or design, costly to undo
```

Use the user's level or choose from the table. State the level and reason before consulting.
An explicit `model=<name>:<effort>` wins. Resolve tiers through `~/.agents/rules/models.md`
when present. Otherwise choose a general reasoning model at medium effort for medium and
the strongest available reasoning model at high effort for high. Report model, effort and
any limitations. Prefer distinct models for council. Report when both use the same model.

## 1. Brief

Use independent subagents that receive only the brief and support the selected model and effort.
Otherwise start a fresh session per consultant with an authorized headless agent CLI.
If Yokai is installed, discover backends with `yokai turn --list` and identifiers with
`yokai turn --list <backend>`. Prefer the current backend when it meets the delegation rules.
If independent sessions are unavailable, return the brief and report the missing opinions.

For a text-only opinion, initialize a separate Git scratch repository per headless session
and supply only the brief. With Yokai, run
`yokai turn <backend> --repo <scratch-repo> --model <id> --effort <effort> - < brief.md`.
Ask each consultant to report its opinion and leave files unchanged. For code inspection, use
a read-only harness session or provide the relevant source excerpts in the brief. Keep the
consultants independent and verify their claims against the evidence. Ask for a line limit in
the Question so the answer stays short.

```
Situation   what is happening, in facts: phase, state, what failed or what is being chosen.
Evidence    paths, SHAs, log excerpts, command output, links. Enough to check, not a summary of it.
Options     2–4 options, each with what it does and what it costs or risks. Include "do nothing / wait"
            when it is real. Same level of detail for every option.
Constraints the mandate (what needs user approval), deadlines, what cannot change (approved RFC, gates).
Question    "Which option, and why? What would change your answer? What did I miss?"
```

Before sending, reread it and remove: your preferred option, words that rank options ("recommended",
"best", "I think", "probably", "obviously"), an option described in more detail than the others, and
any order that puts your choice first or last on purpose. Give paths when the evidence is large.

Done when the brief has the parts its level needs and no trace of your conclusion.

## 2. Decide and record

Read the answer(s), then decide. You may disagree; say why. In a council, when the two disagree and the
decision falls under the mandate, bring the user the options with both views, one question at a time.

Use the run log, session Brain note or chat, in that order. Record the level, the question, the
options, each view in one or two lines, the decision, the reason and how to undo it. A decision that
outlives the task also goes where it lasts: the RFC or ADR, or a comment on the issue.

Done when the decision and every view are written down.
