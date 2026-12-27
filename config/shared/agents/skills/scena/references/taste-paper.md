# Paper

Paper comes from [The River Returns](https://github.com/hypo-labs/scena/blob/26abd40516add7f52deca8eefa3c815a84685a0b/docs/examples/the-river-returns.html),
the example in the Scena README. Use Fraunces for headings, Instrument
Sans for prose and controls, and thin rules to organize the page. Choose
the layout and interactions for the reader's task.

## Palette

| Token | Value | Role |
| --- | --- | --- |
| `--paper` | `#f7efe2` | Page and light surfaces |
| `--ink` | `#2d2118` | Main text |
| `--muted` | `#674c3c` | Supporting text |
| `--line` | `#cdbba7` | Borders and section rules |
| `--rust` | `#833e2a` | Links, emphasis, and keyboard focus |
| `--dark` | `#412c20` | Filled controls with paper text |

Set `color-scheme: light`. Use `#eadcca` for the hover background of
quiet controls. The example uses `#995238` for small labels and
`#ffc099` for the same labels on dark selected controls. It uses
`#a79574` as a fallback behind imagery.

## Type

Use [Fraunces](../assets/taste/fraunces.woff2) for titles and section
headings, with `Georgia, serif` as fallbacks. The example sets its main
title at weight 530, line height 0.84, and tracking -0.056em. It uses
rust italic emphasis at weight 450 and section headings at weight 570,
line height 1.05, and tracking -0.035em. Scale titles to the available
width and the amount of copy.

Use [Instrument Sans](../assets/taste/instrument-sans.woff2) for prose
and controls, with `system-ui, sans-serif` as fallbacks. The example
uses 17px body text with a line height of 1.45 and 16px controls at
weight 600.

Embed both WOFF2 files as base64 data URLs in inline `@font-face`
rules with `font-display: swap`. Set `font-weight: 100 900` for Fraunces
and `font-weight: 400 700` for Instrument Sans. Include the [Fraunces](../assets/taste/fraunces-ofl.txt) and
[Instrument Sans](../assets/taste/instrument-sans-ofl.txt) licenses in
HTML comments alongside the fonts.

## Surfaces and interaction

Use square surfaces, 1px rules, and whitespace to separate content.
Keep quiet controls transparent on paper. Use dark fill with paper text
for selected controls. Set a 3px rust focus outline with a 3px offset.
