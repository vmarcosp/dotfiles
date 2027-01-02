# Visual HTML artifact for reading on a phone

Trigger: "algo mais visual", "monta um artefato pra eu ler no iphone", a research digest or
infographic the user will open on his phone. Build a standalone visual HTML page and follow
the intended publication destination.

## Shape

One HTML file, mobile-first, offline, under 5 MiB:

- viewport: `width=device-width, initial-scale=1, viewport-fit=cover`;
  `font-size: clamp(...)`; single column under ~620px, two-column card grid on desktop.
- Inline all CSS and JS. Keep the page offline.
- Use [Taste Lume](../../taste-lume/SKILL.md) for the default typography, palette and
  offline assets. When the user requests another style, embed its fonts and apply its
  editorial system.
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

For all new standalone Scena artifacts, use the private authenticated
`Artifacts` organization on `https://artifacts.marcos.id` by default,
independent of host or reader device. Use the current user's Scena profile.
Check the authenticated account. From the organization list, use the ID
of the owner's personal `Artifacts` organization for `<ORG>`. Stop if
the match is missing or ambiguous.

```sh
scena auth status --remote https://artifacts.marcos.id
scena org list --remote https://artifacts.marcos.id
scena inspect <file>.html --json --agent
scena publish <file>.html --remote https://artifacts.marcos.id \
  --organization <ORG> \
  --expect-revision <digest> --agent
```

Use the revision digest from inspect. For an existing review, keep its server
and ID, using `--review <id>` instead of creating a new review.
Keep the organization's authenticated visibility and existing access grants.
If authentication or access fails, recover it through the intended account
or report the limitation. Never publish to another organization or a public
destination as a fallback.

Publish returns `browser_url` and `id`. Verify the review appears in
`scena list --remote <server>` for the authenticated owner, using the selected server
(`https://artifacts.marcos.id` for new default reviews).
Check the exact returned browser link with the intended account when possible.
An HTTP response or login page alone does not establish authenticated access.
Return the private link plus one line describing the visual in pt-BR.
For a requested local app or file, read `~/.agents/rules/remote-dev.md`.
