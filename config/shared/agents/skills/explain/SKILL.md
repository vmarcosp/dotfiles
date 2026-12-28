---
name: explain
description: Create a short en-US technical explainer MP4 for the X feed in the visual identity of marcos.id.
disable-model-invocation: true
---

# Explain

Run only on explicit invocation. `/explain <topic or repository>` delivers a silent video that works from start to finish without clicks. Use `/demo` for product tours. Keep QA recordings in the project's evidence workflow.

## Make the video

1. **Trace the mechanism.** Read the relevant code, configuration or primary source. Pick one engineering question. Identify the input, state changes, branch or dependency, and observable result. Distinguish a simulated trace from measured behavior. Use safe sample identifiers and omit private data.
2. **Create a project.** Resolve `SKILL_DIR` to the directory containing this file. Choose a lowercase slug. Run the commands below in order, retaining the printed project path across shells. Every new run gets a unique directory under `~/Videos/explain/<slug>/` on all machines. Keep every output there, including any extra plans or QA images. Edit only the project copy.
   ```bash
   project=$("$SKILL_DIR/scripts/new" forge)
   printf '%s\n' "$project"
   ```
3. **Compose.** The [template](template/index.html) includes the approved [Forge animation](template/scene.js). Replace the topic, accessible title and description, signature and scene groups in `index.html`. Write the timeline in `scene.js`. Preserve the shared visual layer below. Use three to five beats in about 20–25 seconds. Open on a meaningful state. Show cause before effect, then hold the result for at least two seconds. Keep the complete explanation in the automatic sequence.
4. **Preview.** Run `"$SKILL_DIR/scripts/render" preview "$project"`. Inspect `preview.jpg` and the individual 390 px frames in `preview/`. Check every label at phone width, including edges, transitions and dark backgrounds. Fix small type, line crossings, abrupt jumps and leftover sample text. Repeat until the diagram matches the source.
5. **Export.** Run `"$SKILL_DIR/scripts/render" export "$project"`. The renderer writes `<slug>.mp4` and `verified.json` after checking the fonts, palette, frame count, dimensions, codec, duration and frame rate. Inspect decoded frames at the start, each transition, two consecutive motion frames and the end. Fix and re-export if needed. Return the local MP4 link, project path, duration, dimensions, fps and any simulated data or limitations. Do not post to X.

## Visual language

- Always write visible copy in US English. Assume a technical reader. Use short labels, real terms and compact values. Let geometry explain dependencies, concurrency and state. Avoid mascots, decorative icons, dashboard panels and explanatory paragraphs.
- Preserve [Lume](template/lume.css), the bundled fonts, grain and square 1080-unit viewBox. Leave the top band open except for one small topic signature. Use an 80-unit inset for headings. Start labels at 38 units. Instrument Serif carries headings, DM Sans labels and IBM Plex Mono identifiers.
- Use the [drawing helpers](template/lume.js) for fine strokes, branching paths and state changes. A trace can reveal concurrent work. A sculptural line drawing can show how independent checks converge. Every moving part should encode a change. Keep inactive paths legible. Use the dark ground for a deliberate change of context. Fade the old title out before the next enters.
- Define `const duration` in seconds and a deterministic `draw(t)` in `scene.js`. Every call must reproduce the frame from time alone, even after a backward seek. The [player](template/player.js) provides autoplay and `window.seek(seconds)`. Keep controls outside the capture. Use local assets only.

## Runtime

The [feed preset](template/format.json) is 1200 × 1200 at 30 fps, H.264 with 4:2:0 color and fast start. Requires Node.js 20+, npm, FFmpeg with libx264 and ffprobe. The launcher caches pinned Playwright under `~/Videos/explain/.runtime/`. It uses `CHROMIUM`, system Chromium or Playwright's browser download, in that order.
