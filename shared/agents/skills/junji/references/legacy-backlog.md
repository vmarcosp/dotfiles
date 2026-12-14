# Legacy run — `BACKLOG.md` instead of the board

A run with `.koi/run/BACKLOG.md` and no `BOARD.json` is a **legacy run**. It finishes in its
Markdown format. The verbs are written for the board; on a legacy run, read each board term as its
`BACKLOG.md` counterpart below and edit the file by hand. A legacy run needs no `koi` CLI.

| Board | Legacy `BACKLOG.md` |
| --- | --- |
| `nextAction` | The `**Next action:**` line. |
| A card in `tasks` | A `### [status] PN - Title` heading and the body under it. |
| `status` | The status tag on the heading: `[todo]` `[planning]` `[building]` `[sealing]` `[done]`, exactly one. |
| `gated: true` | A `[gated]` tag before the status tag. |
| `description` | The heading's body. Compacting a done phase rewrites it to the 1-2 line outcome. |
| `NOTES.md` | The `## Carry-forward decisions` section of `BACKLOG.md`. |
| `koi board status` | Read the file: the current card is the one heading in flight, else the first `[todo]`. |
| `koi board move` | Rewrite the status tag on the heading, one status per step. |
| The card's `yokai` object | Tier and reason under `phases` in `.koi/run/yokai.yml`. Junji leaves that file alone. |

## Headings

- Tag order is fixed: `### [gated] [<tier>] [<status>] PN - Title`. Yokai reads tags only up to the
  status tag, so a tag placed after it hides the phase.
- A tier tag (`[low]` `[medium]` `[high]` `[ultra]`) is an optional legacy annotation. Keep one that
  is already on a heading; write new headings without one.
- `[plain]` and `[swarm]` are retired. Drop them whenever you rewrite a heading.
- Phase ids are `P` plus digits; yokai parses only that shape. New phases continue `P{max+1}`.
- A phase plan's `Status:` line points at the heading; the tags live only on the heading.

## Refine shapes

```text
### [todo] P0 - First real slice
Goal. Source files. What to read. Acceptance checks.

### [gated] [todo] P2 - Irreversible step
GATED: explicit human go-ahead. depends_on: P1.

### [done] P0 - First real slice
One-line outcome. Verification green. → `.koi/run/phases/phase-00-first-slice.md`.
```

## Both formats present

`BOARD.json` next to `BACKLOG.md` is a conflict. Surface it to the human before writing anything.
