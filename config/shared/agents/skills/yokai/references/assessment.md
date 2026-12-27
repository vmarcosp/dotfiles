# Phase assessment

Assess execution difficulty, not duration, priority, or how the work might be split
across workers. Read BACKLOG phase scope, dependencies, CONTEXT's verification bar,
relevant plans and repository code. Use phase IDs as keys. Existing assignments are
user choices: retain them unless a concrete scope change justifies a reviewed revision.

## Weight: tier

- `low`: mechanical, locally specified changes with established patterns and clear checks.
- `medium`: a bounded implementation requiring ordinary design and debugging.
- `high`: cross-module changes, subtle invariants, substantial uncertainty or difficult validation.
- `ultra`: the hardest unsplittable reasoning task; explain why high is insufficient.

Do not infer difficulty from file count, title length or a desire to use the most
expensive model. State a short concrete reason tied to the phase. Suggest splitting
oversized work to the user; assessment does not rewrite the Junji backlog.

Every Build phase is one coder and then one judge. Do not choose or record a
plain/swarm execution mode.

## Scope

Assess unfinished phases only, including human-gated phases without approving them.
Never create IDs absent from BACKLOG. Report orphaned mapping entries for explicit
cleanup; do not silently reassign them to another phase after renumbering.

## Review and approval

For BOARD.json runs, save the approved `model-tier` and `reason` inside the matching card’s `yokai` object. Preserve its existing fields and every other card. Keep carry-forward prose in NOTES.md. A complete mapping on a card is authoritative. A conflicting YAML phase mapping needs reconciliation before execution.

For legacy BACKLOG.md runs, keep the current effort YAML representation:

```yaml
# .koi/run/yokai.yml — preserve all unrelated overrides
phases:
  P2:
    tier: high
    reason: Changes shared session lifetime and recovery invariants.
```

Show the mapping for review before saving. After human approval through this skill,
save tier and reason; the saved mapping is authoritative. Do not create
`reviewed_sha256` fields or send the user through another CLI approval step.
Existing legacy fingerprints are ignored by Yokai. A leftover `strategy` field is
ignored and dropped the next time the file is saved. Reconsider choices when scope
changes justify revisions, preserving existing choices otherwise. Headless execution
accepts complete mappings and stops on missing or incomplete entries, not receipt
or scope-hash mismatches. Never treat assessment as approval to run gated work.

Junji remains independent of these settings. Do not add tier tags to headings or
phase plans. Assessment neither approves gated actions nor edits verification criteria.
