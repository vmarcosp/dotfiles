# Folio

Give the reader one clear path through a long argument. Use a cool page,
serif prose, and space for notes. In an interactive explanation, keep the
question and the response close enough to read together.

## Palette

| Token | Value | Role |
| --- | --- | --- |
| `--page` | `#f7f7fc` | Page and selected control text |
| `--ink` | `#201d39` | Main text |
| `--indigo` | `#52409b` | Emphasis, links, selection, and focus |
| `--muted` | `#595572` | Notes and captions |
| `--rule` | `#c8c6df` | Section dividers |
| `--wash` | `#e8e5f5` | Quiet highlights and hover |

## Type

Use [Literata](../assets/taste/literata.woff2) for prose and titles, with
Georgia and serif fallbacks. Set body text at 18–21px with 1.65–1.75 line
height and a measure near 65ch. Keep the title at weight 400 and about
1.15 line height. Use [Literata Italic](../assets/taste/literata-italic.woff2)
for a key phrase or quotation. Both cuts span 200–900.

Use [Manrope](../assets/taste/manrope.woff2) (200–800) for section headings,
notes, and controls, with a sans-serif fallback. Set headings at weight 700.

Embed the cuts you use as base64 WOFF2 data URLs in inline `@font-face`
rules with the listed weight ranges and `font-display: swap`. Declare the
italic face with `font-style: italic`. Include the [Literata](../assets/taste/literata-ofl.txt)
and [Manrope](../assets/taste/manrope-ofl.txt) licenses as HTML comments.

## Surfaces and interaction

Set `color-scheme: light`. Let whitespace separate paragraphs. Reserve
hairlines for chapter breaks. A single indigo engraving or landscape can
introduce the subject. Keep the text clear of the illustration.

Align a note with the passage it explains. On phones, put it after the
passage. Let a diagram span the reading column and its margin. Use rounded
outline controls with an indigo fill for the selected option. Give keyboard
focus a 3px indigo outline with a 3px offset.
