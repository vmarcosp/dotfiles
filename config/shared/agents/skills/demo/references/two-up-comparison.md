# Two-up comparison video

Use when one flow is recorded twice (default vs themed instance, before vs after) and the deliverable is one 1920×1080 video with a title card and both takes side by side.

## 1. Record both takes

- Use 60 fps for both takes. The two plans differ only in `url`; keep steps and timings identical so the takes stay in sync.
- The compositor makes 1920×1080 clips; the browser window inside each clip is the crop `1640:946:140:66`.
- Check each take's frame count against its plan before composing (expected `sum(round(step.seconds × fps))`).

## 2. Render cards with a Playwright screenshot

Build two 1920×1080 HTML pages (intro card and labels background) and screenshot them at viewport 1920×1080, `deviceScaleFactor: 1`. Use the compositor background `#e4e3df` so the cropped takes sit seamlessly.

- Choose locally available fonts (for example Fraunces, Instrument Sans and IBM Plex Mono). Embed font files as base64 data URLs in the page CSS; `page.setContent` has no base URL for relative font paths.
- Intro: kicker (`PRODUCT · COMPARISON`), serif title, one-line subtitle, short accent rule. 3 s.
- Background: same title at top, labels at y≈238 aligned to x=48 and x=972, small footer note. Takes go at y=300, x=48 and x=972, each 900×519.

## 3. Compose with ffmpeg

Title card:

```bash
ffmpeg -loop 1 -framerate 60 -t 3 -i title.png -vf format=yuv420p -r 60 \
  -c:v libx264 -preset medium -crf 16 -movflags +faststart -an intro.mp4
```

Side by side (`T` = take duration in seconds):

```bash
ffmpeg -loop 1 -framerate 60 -t "$T" -i bg.png -i a.mp4 -i b.mp4 -filter_complex \
 "[1:v]crop=1640:946:140:66,scale=900:519:flags=lanczos,setsar=1[a];\
  [2:v]crop=1640:946:140:66,scale=900:519:flags=lanczos,setsar=1[b];\
  [0:v]format=rgb24[bg];\
  [bg][a]overlay=48:300:shortest=1[tmp];\
  [tmp][b]overlay=972:300:shortest=1,fps=60,format=yuv420p[v]" \
 -map "[v]" -r 60 -c:v libx264 -preset medium -crf 16 -movflags +faststart -an sbs.mp4
```

Concat (same codec settings, so `-c copy` works):

```bash
printf "file 'intro.mp4'\nfile 'sbs.mp4'\n" > list.txt
ffmpeg -f concat -safe 0 -i list.txt -c copy final.mp4
```

## 4. Verify

- `ffprobe`: duration = intro + take; `nb_frames` = duration × 60.
- Sample frames at the title, just after the comparison starts, mid and end (`ffmpeg -ss <t> -i final.mp4 -frames:v 1 out.png`) and inspect them.
- Contact sheet on each take: `ffmpeg -i take.mp4 -vf "fps=1/2,scale=480:-1,tile=4x2" -frames:v 1 sheet.png`.
- Both panels should show the same navigation at the same moment; a lag or a step on one side only means the plans differ.
