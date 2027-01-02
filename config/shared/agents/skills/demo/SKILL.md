---
name: demo
description: Record commercial browser demos or capture unedited QA evidence from a Playwright flow.
disable-model-invocation: true
---

# Browser recording

Run `/demo` on explicit invocation. QA can call the evidence recorder directly. Resolve this skill's directory as `SKILL_DIR`.

Both workflows use Bash, Node.js 20+ and npm. Recording also needs FFmpeg with libx264 and ffprobe.
The launcher caches locked dependencies outside the checkout. It uses `CHROMIUM` if set, then system
`chromium`, or downloads Playwright Chromium. Allow network access for initial downloads.

- For QA, PR evidence or bug reproduction, follow [Evidence](EVIDENCE.md) and stop there.
- For a product story or launch video, follow the commercial workflow below. An edited demo cannot verify a result.

## Commercial demo

1. **Choose the story.** Use the supplied URL and one audience benefit. Inspect the live site in an isolated Chromium context at 1600×880. Identify the opening, 2–4 moments and final result. Confirm unique visible selectors, destination URLs and scroll positions. Keep private profiles, credentials and unrelated tabs out of the take. Use safe demo data and reversible interactions.
2. **Plan motion.** Write a JSON plan outside the repository using the format below. Default to 15–25 seconds, silent. Hold the loaded opening for 1–2 seconds. Allow 2–4 seconds per viewport of scroll, 0.8–1.5 seconds for each zoom, and 2–3 seconds to read the result. Keep the headline and controls in frame. Return wide before changing sections. End on the product benefit.
3. **Rehearse.** Run `"$SKILL_DIR/scripts/record" --rehearse plan.json`. Check the step and frame totals. This runs the same browser actions and clock without screenshots, rendering or encoding. It makes real changes. Reset demo data before recording.
4. **Render.** Run `"$SKILL_DIR/scripts/record" plan.json output.mp4` with a fresh output path. Honor an explicit output path. Otherwise use the user's video folder, with a unique name such as `demo/<slug>-<timestamp>.mp4`. Save the matching plan in `demo/plans/`. Create both directories if missing. The bundled compositor uses a warm neutral background, restrained shadow, minimal window with hostname, eased scrolling, cursor and click feedback. Preserve this look unless asked to change it.
5. **Review.** Require a successful frame count check. Extract and inspect the opening, each focus, scroll midpoint, click destination and ending with FFmpeg. Check movement in consecutive frames. Fix clipped text, loading states, misplaced cursors, unintended jumps or blank frames and render again. Deliver the local MP4 link, duration, resolution, actual frame rate and any limitations. Keep the plan for reuse.
   - If encoding stops partway, a playable MP4 can still be incomplete. Compare its decoded frame count with the sum of each step’s rounded frame count; rerender to a fresh output path if needed.

## Plan format

Adapt selectors and timings to the inspected page. A step interpolates from the previous pose. A step with only seconds holds it.

```json
{
  "url": "https://example.org/",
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
    {"seconds": 1.2, "target": "main a:has-text('Product')", "zoom": 1.45},
    {"seconds": 2.5}
  ]
}
```

- `scroll` is an absolute document Y in CSS pixels or `"bottom"`. Use separate scroll and focus steps. The recorder scrolls the document, not nested panes.
- `target` is a unique Playwright selector. It moves the cursor to the element center. Optional `zoom` fits the element up to 1.7×. `wide` resets the camera. `click` acts at the end of the step. Use `expectURL` for same-tab navigation.
- Default output is H.264 MP4, 1920×1080 at 60 fps. Capture steps the browser clock per frame, so rendering can take longer than playback. Native media and CSS animations may run at a different cadence. Use `"clock": false` for sites incompatible with controlled time. Review timing again. Use 30 fps if necessary and report why. Never duplicate a 30 fps recording to claim 60 fps.

## Startup and rehearsal

Set a top-level `"ready": "main[data-loaded]"` to wait for a unique visible selector on the main page before the first frame. Pick a control that appears once the app can accept input. The recorder advances the controlled clock in 100 ms increments while waiting. It stops after 10 seconds of real or virtual time. With `"clock": false`, only real time applies. Without `ready`, the recorder keeps its 600 ms startup delay. Both paths wait for fonts.

For optional visual checks, run `"$SKILL_DIR/scripts/record" --rehearse plan.json --screenshots NEW_DIRECTORY`. Use a fresh directory name under an existing trusted parent. The recorder creates a private directory and saves viewport PNGs (`001.png`, `002.png`, …) after each step passes its checks. A failed step leaves earlier images in place. Rehearsal skips video encoding in both modes.

Screenshots may expose user data, including typed text and preferences visible on the page. Use disposable data, keep the images private and delete them after review.

## Interactive scenes

Use string maps for public UI settings. The recorder seeds `preferences` in localStorage and `sessionStorage` in sessionStorage before page scripts run. It seeds only top-level documents on the plan URL's origin, including reloads. Same-origin frames can read shared storage. Keep secrets, authentication data, private profiles and executable code out of plans.

For a comment flow, click the embedded control, focus the editor, then type and submit.

```json
{
  "url": "https://example.org/review",
  "preferences": {"theme": "blue"},
  "sessionStorage": {"mode": "review"},
  "steps": [
    {"seconds": 1, "frame": "iframe", "target": "button", "click": true, "expect": "textarea"},
    {"seconds": 0.8, "target": "textarea", "click": true},
    {"seconds": 2, "type": "Ship it, José!", "press": "Control+Enter", "expect": "text=Comment posted"},
    {"seconds": 1, "press": "Escape", "expect": {"selector": "textarea", "state": "hidden"}},
    {"seconds": 2}
  ]
}
```

- `frame` selects one iframe in the main page. Clicks check the actual pointer position in both documents. Use unscaled, unrotated frames. A covered or moved target stops the take.
- `type` inserts Unicode text into the focused editor over the step's frames. It preserves grapheme clusters. Use `press` for a Playwright key or shortcut at the end of the step. Text insertion fires input events without individual keydown events.
- `expect` waits up to five seconds after a step. A string requires a visible selector on the main page, even after a frame click. Use `{"frame":"iframe","selector":".saved","state":"visible"}` to check inside a frame. States are `visible` (default), `hidden`, `attached` and `detached`. Use `expectURL` for the main page URL. Add a timed hold for delayed UI changes under the controlled clock.

For a canvas, measure `[x,y]` in the main 1600×880 viewport's CSS pixels. Rehearse the route and check the result. Keep scrolling and selector clicks separate.

```json
[
  {"seconds": 0.6, "point": [440,470]},
  {"seconds": 0.8, "point": [800,580], "drag": true},
  {"seconds": 0.8, "drag": {"from": [800,580], "to": [1160,470]}, "expect": "text=Route complete"},
  {"seconds": 2}
]
```

A point moves the cursor. `drag: true` holds the left button from the previous point to this one. Explicit `from` and `to` start immediately at `from`. Approach that point first for continuous motion. Both forms release at the destination. Keep endpoints at least one CSS pixel apart on visible, non-interactive surfaces in the main document. The recorder checks the actual hit at both endpoints and suppresses native click events from a drag. Use selector clicks for controls. Clicks always require a selector.


## Two-up comparison

For the same flow recorded twice, compose the two clips into one 1920×1080 video. See [the two-up comparison recipe](references/two-up-comparison.md).
