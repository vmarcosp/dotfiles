---
name: taste-lume
description: Use when Marcos requests Lume or the marcos.id identity for a new or existing Scena HTML artifact.
---

# Taste Lume

Use by default for Marcos's Scena artifacts unless he requests another visual style.
Resolve `SKILL_DIR` to the directory containing this file.
Load the installed `scena` skill for artifact, access, inspection and publication instructions.
Local rendering needs only Python 3. If the skill or CLI is missing, limit work to local drafts
and offline checks. Report any blocked inspection, revision or publication. Use Scena's freeform HTML path without a
`--taste` argument. Keep the upstream skill and its taste registry unchanged.

1. Identify the reader, task and destination. For a new artifact, start with the appropriate
   Scena document or interactive starter, or copy [the index example](examples/index.html).
   For a revision, confirm the authorized server, owner and review ID. Export the current HTML,
   save its SHA-256, version, access and thread state privately, and work on a copy.
   Stop on a conflicting edit or unclear ownership.
2. Choose a composition using [the design notes](DESIGN.md). Adapt [the example CSS](examples/index.css)
   to the document's editorial selectors. Preserve product mockups, specimen type, data encodings,
   illustrations and embedded interfaces. Check every control, ID, anchor, link and script against
   the original. Keep the reading order and the author's wording.
3. Run the [renderer](scripts/render.py) with Python 3. It embeds the [tokens](assets/tokens.css),
   fonts, notices, grain, mark and your CSS into one UTF-8 HTML file. Supply the entire editorial
   layer each time. Reapplying replaces the marked layer, including legacy `data-taste="marcos"` layers.
   New output uses `data-taste="lume"`. Inspect the insertion point in
   unusual HTML, especially inline templates containing head or body tags.

   ```sh
   python3 "$SKILL_DIR/scripts/render.py" source.html editorial.css ready.html
   ```

4. Open the result offline in a fresh browser at 390 and 1280 CSS pixels in light and dark.
   Inspect screenshots. Check contrast, keyboard focus, reduced motion, reading order, text wrapping,
   controls and charts. Confirm the fonts load, no new requests occur and the file fits 5 MiB.
   For a revision compare text, scripts, targets and interactions. Keep any APIs subject to Scena's
   per-revision approval. Fix regressions before publishing.
5. Run `scena inspect ready.html --json` before publishing. Follow Scena for the authorized destination.
   For an existing hosted review, recheck its remote version and digest immediately before publishing. Use `scena publish ready.html --remote "$server"
   --review "$id" --expect-revision "$digest" --json` with the **new file's** inspected digest.
   This flag checks the upload, not the remote head. Verify the resulting ID, exported digest,
   comments, permissions and canvas placements. Leave public snapshots pinned. Return the existing
   review URL and keep the previous HTML for rollback. For a new review, verify its intended access
   and return its browser link.

## Examples

- `$taste-lume Crie um índice de leituras com os títulos, datas e links deste arquivo.`
  Use the split index and dotted leaders. On a phone place the introduction before the list.
- `$taste-lume Revise este review sem alterar os dados ou o simulador: <URL>`
  Restyle the editorial frame, retain the simulator's own palette, test its inputs and update the same ID.
