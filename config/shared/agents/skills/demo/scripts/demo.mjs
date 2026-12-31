import { chromium } from 'playwright'
import { spawn, execFileSync } from 'node:child_process'
import { once } from 'node:events'
import { readFileSync, existsSync, mkdirSync, writeFileSync } from 'node:fs'
import {
  validate,
  seed,
  checkHit,
  checkDragHit,
  installDragGuard,
  setDragging,
  typer,
} from './interactions.mjs'

const [, , first, second, flag, screenshots] = process.argv
const rehearse = first === '--rehearse'
const plan = rehearse ? second : first
const output = rehearse ? undefined : second
const extra = process.argv.length !== 4
if (
  !plan ||
  (!rehearse && (!output?.endsWith('.mp4') || extra)) ||
  (rehearse && extra && (process.argv.length !== 6 || flag !== '--screenshots' || !screenshots))
)
  throw Error('Usage: record plan.json output.mp4 | record --rehearse plan.json [--screenshots NEW_DIRECTORY]')
if (!rehearse && existsSync(output)) throw Error('Choose a new output path')
function readPlan() {
  const data = readFileSync(plan, 'utf8')
  try {
    return JSON.parse(data)
  } catch {
    // SyntaxError can include an excerpt of the plan.
    throw Error('Invalid plan JSON')
  }
}
const {
  url,
  ready,
  steps,
  fps = 60,
  clock = true,
  preferences = {},
  sessionStorage = {},
} = readPlan()
let protocol
try {
  protocol = new URL(url).protocol
} catch {
  throw Error('Expected HTTP(S) URL')
}
if (
  !/^https?:$/.test(protocol) ||
  ![30, 60].includes(fps) ||
  !Array.isArray(steps) || !steps.length
)
  throw Error('Expected HTTP(S) URL, 30 or 60 fps and at least one step')
if (ready !== undefined && (typeof ready !== 'string' || !ready.trim()))
  throw Error('Expected a nonempty ready selector')
const settings = { preferences, sessionStorage }
validate(steps, fps, settings)
if (screenshots) mkdirSync(screenshots, { mode: 0o700 })
const { render } = rehearse ? {} : await import('./frame.mjs')
const browser = await chromium.launch({
  executablePath: process.env.CHROMIUM,
  args: ['--hide-scrollbars'],
})
const ff = !rehearse && spawn(
  'ffmpeg',
  [
    '-loglevel',
    'error',
    '-n',
    '-f',
    'rawvideo',
    '-pixel_format',
    'rgba',
    '-video_size',
    '1920x1080',
    '-framerate',
    String(fps),
    '-i',
    '-',
    '-an',
    '-c:v',
    'libx264',
    '-preset',
    'veryfast',
    '-crf',
    '16',
    '-pix_fmt',
    'yuv420p',
    '-movflags',
    '+faststart',
    output,
  ],
  { stdio: ['pipe', 'ignore', 'inherit'] },
)
const finished = ff && once(ff, 'close')
if (ff) ff.stdin.on('error', (e) => console.error(e.message))
let count = 0
let index = 0
try {
  const page = await browser.newPage({
    viewport: { width: 1600, height: 880 },
    deviceScaleFactor: 1.2,
  })
  const cdp = !rehearse && await page.context().newCDPSession(page)
  if (clock) {
    const start = Date.now()
    await page.clock.install({ time: start })
    await page.clock.pauseAt(start + 1000)
  }
  async function settle() {
    await page.waitForLoadState('load')
    if (clock) await page.clock.runFor(600)
    else await page.waitForTimeout(600)
    await page.evaluate(() => document.fonts.ready)
  }
  if (Object.keys(preferences).length || Object.keys(sessionStorage).length)
    await seed(page, url, settings)
  if (steps.some((step) => step.drag)) await installDragGuard(page)
  try {
    await page.goto(url)
  } catch {
    throw Error('Failed to navigate to the initial URL')
  }
  if (ready) {
    const target = page.locator(ready)
    const deadline = performance.now() + 10000
    // Playwright polls in real time. Keep page timers moving between checks.
    for (let elapsed = 0; ; elapsed += 100) {
      try {
        await target.waitFor({ state: 'visible', timeout: clock ? 50 : 10000 })
        break
      } catch (error) {
        if (error.name !== 'TimeoutError') throw Error('Invalid ready selector')
        if (!clock || elapsed >= 10000 || performance.now() >= deadline)
          throw Error('Timed out waiting for ready selector')
        await page.clock.runFor(100)
      }
    }
    await page.evaluate(() => document.fonts.ready)
  } else await settle()
  let pose = { x: 800, y: 440, cx: 800, cy: 440, z: 1 }
  const clamp = (n, lo, hi) => Math.max(lo, Math.min(hi, n))
  for (const step of steps) {
    index++
    const frames = Math.round(step.seconds * fps)
    const scope = step.frame ? page.frameLocator(step.frame) : page
    const target = step.target && scope.locator(step.target)
    const type = step.type && typer(page, step.type)
    const [start, max] = await page.evaluate(() => [
      scrollY,
      Math.max(0, document.documentElement.scrollHeight - innerHeight),
    ])
    const end =
      step.scroll === 'bottom' ? max : clamp(step.scroll ?? start, 0, max)
    const next = { ...pose }
    if (step.wide) Object.assign(next, { cx: 800, cy: 440, z: 1 })
    if (target) {
      const box = await target.boundingBox({ timeout: 5000 })
      if (!box || !(await target.isVisible()))
        throw Error('Hidden target')
      const x = box.x + box.width / 2,
        y = box.y + box.height / 2 + start - end
      if (x < 0 || x >= 1600 || y < 0 || y >= 880)
        throw Error('Scroll to the target first')
      next.x = x
      next.y = y
      if (step.zoom) {
        const z = clamp(
          Math.min(step.zoom, 1540 / box.width, 820 / box.height),
          1,
          1.7,
        )
        Object.assign(next, {
          z,
          cx: clamp(x, 800 / z, 1600 - 800 / z),
          cy: clamp(y, 440 / z, 880 - 440 / z),
        })
      }
    }
    if (step.drag?.from) {
      ;[pose.x, pose.y] = step.drag.from
    }
    const point = step.point ?? step.drag?.to
    if (point) [next.x, next.y] = point
    if (step.drag) {
      await page.mouse.move(pose.x, pose.y)
      await checkDragHit(page, pose)
      await checkDragHit(page, next)
      await setDragging(page, true)
      await page.mouse.down()
    }
    for (let i = 1; i <= frames; i++) {
      const t = i / frames,
        s = t ** 3 * (10 + t * (-15 + 6 * t))
      const current = {}
      for (const k in pose) current[k] = pose[k] + s * (next[k] - pose[k])
      if (end !== start)
        await page.evaluate(
          (y) => scrollTo({ top: y, behavior: 'instant' }),
          start + s * (end - start),
        )
      await page.mouse.move(current.x, current.y)
      if (type) await type(t)
      if (clock)
        await page.clock.runFor(
          Math.round(((count + 1) * 1000) / fps) -
            Math.round((count * 1000) / fps),
        )
      count++
      if (rehearse) continue
      const { data } = await cdp.send('Page.captureScreenshot', {
        format: 'jpeg',
        quality: 96,
      })
      const pixels = await render(
        Buffer.from(data, 'base64'),
        new URL(page.url()).host,
        current,
        step.click ? Math.max(0, 1 - (frames - i) / (fps * 0.12)) : 0,
      )
      if (ff.stdin.destroyed) throw Error('Encoder stopped')
      if (!ff.stdin.write(pixels)) await once(ff.stdin, 'drain')
    }
    pose = next
    if (step.drag) {
      await checkDragHit(page, pose)
      await page.mouse.up()
      await setDragging(page, false)
    }
    if (step.press) await page.keyboard.press(step.press)
    if (step.click) {
      await checkHit(page, step, target, pose)
      await page.mouse.click(pose.x, pose.y)
    }
    if (step.expectURL)
      await page.waitForURL(step.expectURL, { timeout: 10000 })
    if (step.drag || step.press || step.click) await settle()
    if (step.expect) {
      const { selector, state = 'visible', frame } = typeof step.expect === 'string'
        ? { selector: step.expect } : step.expect
      const root = frame ? page.frameLocator(frame) : page
      await root.locator(selector).waitFor({ state, timeout: 5000 })
    }
    if (screenshots) {
      // Preserve filesystem resolution of symlinks followed by '..'.
      const path = screenshots + '/' + String(index).padStart(3, '0') + '.png'
      writeFileSync(path, await page.screenshot(), { mode: 0o600, flag: 'wx' })
    }
  }
} catch (error) {
  // Playwright call logs can contain selectors, DOM excerpts and input values.
  if (index) {
    const detail = error.message.split(':')[0].split('\n')[0]
    throw Error('Step ' + index + ' failed (' + error.name + '): ' + detail)
  }
  throw error
} finally {
  if (ff) ff.stdin.end()
  await browser.close()
}
if (rehearse) {
  console.log('Rehearsed', steps.length, 'steps,', count, 'frames')
  process.exit(0)
}
if ((await finished)[0] !== 0) throw Error('Encoding failed')
const result = JSON.parse(
  execFileSync('ffprobe', [
    '-v',
    'error',
    '-count_frames',
    '-select_streams',
    'v:0',
    '-show_entries',
    'stream=width,height,codec_name,avg_frame_rate,nb_read_frames',
    '-of',
    'json',
    output,
  ]),
).streams[0]
if (
  result.width !== 1920 ||
  result.height !== 1080 ||
  result.codec_name !== 'h264' ||
  result.avg_frame_rate !== fps + '/1' ||
  Number(result.nb_read_frames) !== count
)
  throw Error('Unexpected output: ' + JSON.stringify(result))
console.log(output, result)
