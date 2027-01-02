# QA evidence

1. **Prepare one run.** Use the project's QA scenario, expected result and safe test data. Set `QA_SHA` to the verified revision of the build under test when available. A missing SHA appears as null in the log. Create a fresh private directory per attempt and profile. Keep the flow there. Review the module before running it because it executes local Node.js code.
2. **Record the actual test.** Resolve `SKILL_DIR` to the demo skill directory. Run `"$SKILL_DIR/scripts/record" evidence flow.mjs output.mp4`. The launcher also installs Playwright's FFmpeg binary. Use the supplied Chromium page for navigation, interactions and assertions. Keep the browser clock real. Preserve loading time, animations and failures. Keep the result visible long enough to inspect. Do not inject UI, hide errors, cut, retime or reconstruct actions.
3. **Verify.** Check the exit code, assertions and timestamped JSONL events. Investigate console, page and network errors. Inspect the action and result in the video. A completed flow alone proves nothing. If the capture misses a state, report the gap and keep any rerun separate.
4. **Return to QA.** Report the profile, expected and observed results, limitations and artifact paths. Keep the original Playwright WebM, H.264 MP4 copy and JSONL together, including failed attempts. Review for secrets before sharing. Keep sensitive originals private.

## Flow contract

Export an async default function. It receives a single page, Node's strict assert and `log(event, data)`. Log safe observations before each assertion. Throw on failure. The recorder closes the context, saves the recording and exits nonzero on a failed assertion. It records the initial tab only for the named outputs. Report popup coverage separately.

Optionally export `profile` with Playwright browser context options. The viewport defaults to 1280×720. Device emulation covers Chromium behavior only. The recorder rounds odd capture dimensions up to even pixels and keeps the CSS viewport unchanged.

```js
export const profile = {
  viewport: { width: 390, height: 844 },
  isMobile: true,
  hasTouch: true,
}

export default async function ({ page, assert, log }) {
  await page.goto(process.env.QA_URL)
  const status = page.getByRole('status')
  assert.equal(await status.innerText(), 'Draft')
  log('tap', 'Save')
  await page.getByRole('button', { name: 'Save' }).tap()
  await status.filter({ hasText: 'Saved' }).waitFor({ timeout: 5000 })
  const actual = await status.innerText()
  log('status', { expected: 'Saved', actual })
  await page.waitForTimeout(500) // Keep the observed result visible in the recording.
  assert.equal(actual, 'Saved')
}
```
