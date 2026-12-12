# Signal

Show how a system behaves. Give the diagram, timeline, or data plot the
most space. Put the explanation near the part that changes. For a static
report, trace one example through the figure and label the result.

## Palette

| Token | Value | Role |
| --- | --- | --- |
| `--page` | `#090f17` | Page and text on mint |
| `--plot` | `#060d15` | Plot background |
| `--panel` | `#101a25` | Controls and readouts |
| `--ink` | `#eef8ff` | Primary text |
| `--muted` | `#aac7d5` | Captions and units |
| `--rule` | `#344959` | Panel dividers |
| `--mint` | `#94ffcf` | Selection, input trace, and focus |
| `--cyan` | `#60dfff` | Output trace and values |
| `--amber` | `#ffbd78` | A contrasting parameter or warning |

## Type

Use [Space Grotesk](../assets/taste/space-grotesk.woff2) (300–700) with a
sans-serif fallback. Set headings at weight 500, line height 1.1, and
tracking around -0.03em. Use 17–19px prose with 1.55 line height.
Use [IBM Plex Mono](../assets/taste/ibm-plex-mono.woff2) (400) at 13–16px
for values, units, and control labels, with a monospace fallback.

Embed both WOFF2 files as base64 data URLs in inline `@font-face` rules
with the listed weights and `font-display: swap`. Include the
[Space Grotesk](../assets/taste/space-grotesk-ofl.txt) and
[IBM Plex Mono](../assets/taste/ibm-plex-mono-ofl.txt) licenses as HTML comments.

## Surfaces and interaction

Set `color-scheme: dark`. Enclose the figure and controls in one fine
border with 14px corners. A faint grid belongs inside a plot where it
helps read position. Label traces directly. Keep glow off the text.

Place controls beside the figure or just above it on phones. Update the
trace and its text equivalent together. Let the reader pause motion and
reset a simulation. Respect reduced motion. Use a mint fill with dark
text for selection and a 3px mint focus outline with a 3px offset.
