---
name: demo
description: Record commercial product demos, launch videos and promotional website tours in a real browser. Exclude proof of work, PR evidence, bug reproduction and QA.
disable-model-invocation: true
---

# Commercial browser demo

Run only on explicit invocation. Make a short video for prospective customers or a public audience.
For proof of work, tests, QA, before/after evidence or PR recordings, leave this skill and follow the project's evidence workflow. In Forge, follow its proof-of-work step. Never use this edited presentation as verification.

1. **Choose the story.** Use the supplied URL and one audience benefit. Inspect the live site in an isolated Chromium context at 1600×880. Identify the opening, 2–4 moments and final result. Confirm unique visible selectors, destination URLs and scroll positions. Keep private profiles, credentials and unrelated tabs out of the take. Use safe demo data and reversible interactions.
2. **Plan motion.** Write a JSON plan outside the repository using the format below. Default to 15–25 seconds, silent. Hold the loaded opening for 1–2 seconds. Allow 2–4 seconds per viewport of scroll, 0.8–1.5 seconds for each zoom, and 2–3 seconds to read the result. Keep the headline and controls in frame. Return wide before changing sections. End on the product benefit.
3. **Render.** Resolve this skill's directory as SKILL_DIR. Run `"$SKILL_DIR/scripts/record" plan.json output.mp4` with a fresh output path. On Marcos's Omarchy PC, use `~/Videos/demo/<slug>-<timestamp>.mp4` for manual and queued recordings. Save the matching plan under `~/Videos/demo/plans/`. Create both directories if missing. Honor an explicit output path. Elsewhere, default to the user's video folder. The bundled compositor uses a warm neutral background, restrained shadow, minimal window with hostname, eased scrolling, cursor and click feedback. Preserve this look unless asked to change it.
4. **Review.** Require a successful frame count check. Extract and inspect the opening, each focus, scroll midpoint, click destination and ending with FFmpeg. Check movement in consecutive frames. Fix clipped text, loading states, misplaced cursors, unintended jumps or blank frames and render again. Deliver the local MP4 link, duration, resolution, actual frame rate and any limitations. Keep the plan for reuse.
   - In chat, `MEDIA:<absolute mp4 path>` arrives as an inline playable video. When he asks for the video "pra download"/as a file, send it as a document via `hermes send` with `[[as_document]]` (see the hermes-agent skill's media-delivery reference).

## Plan format

Adapt selectors and timings to the inspected page. A step interpolates from the previous pose. A step with only seconds holds it.

```json
{
  "url": "https://marcos.id/",
  "fps": 60,
  "steps": [
    {"seconds": 1.5},
    {"seconds": 1.4, "target": "h1", "zoom": 1.15},
    {"seconds": 1.5},
    {"seconds": 1, "wide": true},
    {"seconds": 3.8, "scroll": "bottom"},
    {"seconds": 1.8},
    {"seconds": 1.3, "target": "main a[href='/projects/']", "click": true, "expectURL": "**/projects/"},
    {"seconds": 1.5},
    {"seconds": 1.2, "target": "main a:has-text('Scena')", "zoom": 1.45},
    {"seconds": 2.5}
  ]
}
```

- `scroll` is an absolute document Y in CSS pixels or `"bottom"`. Use separate scroll and focus steps. The recorder scrolls the document, not nested panes.
- `target` is a unique Playwright selector. It moves the cursor to the element center. Optional `zoom` fits the element up to 1.7×. `wide` resets the camera. `click` acts at the end of the step. Use `expectURL` for same-tab navigation.
- Default output is H.264 MP4, 1920×1080 at 60 fps. Capture steps the browser clock per frame, so rendering can take longer than playback. Native media and CSS animations may run at a different cadence. Use `"clock": false` for sites incompatible with controlled time. Review timing again. Use 30 fps if necessary and report why. Never duplicate a 30 fps recording to claim 60 fps.
- Requires Node.js, npm, FFmpeg with libx264 and ffprobe. The launcher caches pinned dependencies outside the checkout. It uses CHROMIUM if set, system chromium if available, or downloads Playwright Chromium.
