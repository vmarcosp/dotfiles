# Punch

Treat the opening like a poster. Lead with a short phrase, a striking
number, or an illustration tied to the subject. Give the reader room
to read the evidence after that first impression.

## Palette

| Token | Value | Role |
| --- | --- | --- |
| `--acid` | `#ecff38` | Opening field and data on violet |
| `--violet` | `#5926d8` | Contrasting section and emphasis on acid |
| `--pink` | `#ff98ca` | Illustration and active controls with ink text |
| `--ink` | `#17141b` | Text on acid or pink, outlines, and rules |
| `--white` | `#ffffff` | Prose and labels on violet |

## Type

Use [Barlow Condensed Black](../assets/taste/barlow-condensed.woff2) (900)
for short uppercase headlines. Scale to the available width. Start at
0.9 line height and check accents and descenders on every line.
Use [Archivo Black](../assets/taste/archivo-black.woff2) (400) for section
titles and big figures. Use [DM Sans](../assets/taste/dm-sans.woff2)
(100–1000) for 17–20px prose and bold controls. Give all three a sans-serif fallback.

Embed the WOFF2 files you use as base64 data URLs in inline `@font-face`
rules with the listed weights and `font-display: swap`. Include the matching
[Barlow Condensed](../assets/taste/barlow-condensed-ofl.txt),
[Archivo Black](../assets/taste/archivo-black-ofl.txt), and
[DM Sans](../assets/taste/dm-sans-ofl.txt) licenses as HTML comments.

## Surfaces and interaction

Set `color-scheme: light`. Separate broad color fields with 3px ink rules.
Pair the headline with a bold silhouette. On small screens give the
illustration its own space and keep the introduction clear of its edges.

Use a consistent scale across comparisons. Put values directly beside
bars. Use 2px rounded outline controls. Fill the selected option pink
with ink text on violet, or ink with acid text on acid. Give focus a 3px
outline in the surrounding text color with a 3px offset.
