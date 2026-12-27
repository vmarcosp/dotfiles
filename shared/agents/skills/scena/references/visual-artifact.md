# Visual HTML artifact for reading on a phone

Trigger: "algo mais visual", "monta um artefato pra eu ler no iphone", a research digest or
infographic the user will open on his phone. The text-first Scena Paper taste is not enough for
this; build a standalone visual HTML page and publish it to his hosted server.

## Shape

One HTML file, mobile-first, offline, under 5 MiB:

- viewport: `width=device-width, initial-scale=1, viewport-fit=cover`;
  `font-size: clamp(...)`; single column under ~620px, two-column card grid on desktop.
- inline all CSS/JS; no external requests. Embed display/body fonts as base64 from
  `skills/scena/assets/taste/` (`fraunces.woff2`, `instrument-sans.woff2`, etc.) with
  `@font-face` and `font-display: swap`.
- editorial system that works well with this user: warm paper ground (`#f4efe6`), ink
  (`#17150f`), one accent (orange `#ff5b2e`) plus 2 secondary accents, heavy serif display
  figures (Fraunces) and a clean sans (Instrument Sans).
- structure for a curated digest: hero (eyebrow, big headline, short deck, source pills),
  stat band (3-4 big numbers), one inverted dark feature card with a real mini-chart
  (stacked bar, funnel, timeline, clock), then a numbered card grid where every card ends
  with its own visual block (metric, timeline dots, chips, flow arrow). Close with a
  "pattern" panel and a source footer with no links.
- real numbers only, from the fetched sources; compute every derived share in Python
  (e.g. 391 / (391 + 13570) = 2.8%), never eyeball a percentage.

## QA before publishing

Take screenshots with headless Chromium (no browser tool needed):

```sh
cd ~/.hermes/cache/scratch
/usr/sbin/chromium --headless=new --no-sandbox --disable-gpu --hide-scrollbars \
  --user-data-dir=$PWD/chrome-shot --window-size=390,3200 \
  --screenshot=shot-mobile.png file://<absolute-path>.html
```

Also shoot 1280x2400 for the desktop grid and inspect with `vision_analyze`. Do not rely on
vision OCR for tiny labels (it misreads digits); use it for layout, contrast and overlap.

Pitfalls:
- Skip scroll-reveal / fade-in load animations on these pages. A screenshot (and a quick phone
  scroll) catches cards mid-animation, reading as washed-out 40%-opacity panels.
- Keep the smallest labels >= 12px and muted colors dark enough; a big dark card on cream needs
  `color` values for body, not inherited ink.
- Legacy `python` f-string CSS writes single braces; double braces only work inside the
  generating f-string, not when patching CSS afterwards.

## Publish to the hosted server

Use HOME=/home/marcos. Publish as a new review in the owner's private single-owner org; the
organization id is `ORG` in `~/.hermes/scripts/armin_paper.py`.

```sh
scena inspect <file>.html --json --agent            # -> revision digest
scena publish <file>.html --remote https://artifacts.marcos.id \
  --organization <ORG> --expect-revision <digest> --agent
```

`scena publish --json` prints `browser_url` and `id`. Verify it landed before reporting:
`scena list --remote https://artifacts.marcos.id | grep <id>` and a curl HEAD returning 200.
Return only the link plus one line describing the visual in pt-BR. Do not hand over the
local HTML path; the phone reads the hosted artifact.
