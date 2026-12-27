# Index

Make it easy to find a value and compare it with its neighbors. Use a Swiss
typographic grid. Align the heading, section labels, and data to the same
few vertical lines.

## Palette

| Token | Value | Role |
| --- | --- | --- |
| `--page` | `#fafaf8` | Page and reversed text |
| `--ink` | `#151514` | Text and structural rules |
| `--red` | `#d8200e` | Key words, selected controls, and focus |
| `--rule` | `#bebebb` | Row and column dividers |
| `--wash` | `#ffe5de` | Hover and highlighted columns |
| `--deep-red` | `#981807` | Text on highlighted columns |

## Type

Use [Archivo](../assets/taste/archivo.woff2) (100–900) with a sans-serif
fallback. Set short titles at weight 750, line height 0.98, and tracking
around -0.04em. Use 16–19px regular text for explanations. Reserve
[IBM Plex Mono](../assets/taste/ibm-plex-mono.woff2) (400) for measurements,
identifiers, and labels, with a monospace fallback.

Embed both WOFF2 files as base64 data URLs in inline `@font-face` rules
with the listed weights and `font-display: swap`. Include the
[Archivo](../assets/taste/archivo-ofl.txt) and
[IBM Plex Mono](../assets/taste/ibm-plex-mono-ofl.txt) licenses as HTML comments.

## Surfaces and interaction

Set `color-scheme: light`. Use square edges. A 5–7px black rule opens the
main comparison. Use 1px dividers within it. Pair an oversized heading
with a short summary. Use large numerals only for actual data or an index.

Keep diagrams at a common scale. Align units and decimal places. When a
reader sorts a table, move the labels and values together. On phones,
stack the summary under the headline and keep row labels visible.

Fill the selected control red with page-colored text. Mark the active
row or column with a label and a pale wash. Give focus a 3px red outline
with a 3px offset.
