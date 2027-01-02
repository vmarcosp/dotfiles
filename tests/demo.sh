#!/usr/bin/env bash
# Integration test. The launcher may download Playwright and its browser on first use.
set -euo pipefail
cd "$(dirname "$0")/.."
record=config/shared/agents/skills/demo/scripts/record
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export QA_SHA=$(git rev-parse HEAD)
cat >"$tmp/page.html" <<'HTML'
<meta name="viewport" content="width=device-width">
<button onclick="setTimeout(() => document.querySelector('p').textContent='Saved', 300)">Save</button>
<p role="status">Draft</p>
HTML
cat >"$tmp/flow.mjs" <<'JS'
export const profile = { viewport: { width: 391, height: 845 }, isMobile: true, hasTouch: true }
export default async ({ page, assert, log }) => {
  await page.goto(new URL('./page.html', import.meta.url).href)
  const status = page.getByRole('status')
  assert.equal(await status.innerText(), 'Draft')
  const start = Date.now()
  await page.getByRole('button').tap()
  await status.filter({ hasText: 'Saved' }).waitFor({ timeout: 5000 })
  const elapsed = Date.now() - start
  log('observed', { elapsed, actual: await status.innerText() })
  assert.ok(elapsed >= 280)
  await page.waitForTimeout(400)
  assert.equal(await status.innerText(), process.env.EXPECT)
}
JS
run() { EXPECT="$2" "$record" evidence "$tmp/flow.mjs" "$tmp/$1.mp4"; }
run pass Saved
if run fail Draft 2>"$tmp/error"; then exit 1; fi
grep -q ERR_ASSERTION "$tmp/error"
for name in pass fail; do
  test -s "$tmp/$name.webm"
  test -s "$tmp/$name.mp4"
  grep -q "$QA_SHA" "$tmp/$name.jsonl"
  grep -q '"width":392,"height":846' "$tmp/$name.jsonl"
done
grep -q flow.completed "$tmp/pass.jsonl"
grep -q flow.failed "$tmp/fail.jsonl"
if run pass Saved 2>"$tmp/error"; then exit 1; fi
grep -q 'Choose a new output path' "$tmp/error"

# A conversion failure must preserve both the raw video and the test failure.
printf '%s\n' '#!/bin/sh' 'exit 42' >"$tmp/ffmpeg"
chmod +x "$tmp/ffmpeg"
if PATH="$tmp:$PATH" run both Draft 2>"$tmp/error"; then exit 1; fi
test -s "$tmp/both.webm"
grep -q ERR_ASSERTION "$tmp/error"
grep -q recording.failed "$tmp/both.jsonl"
echo "Demo evidence OK"
