import { chromium } from 'playwright'
import { spawn, execFileSync } from 'node:child_process'
import { once } from 'node:events'
import { readFileSync, existsSync } from 'node:fs'
import { render } from './frame.mjs'

const [, , plan, output] = process.argv
if (!plan || !output?.endsWith('.mp4'))
  throw Error('Usage: record plan.json output.mp4')
if (existsSync(output)) throw Error('Choose a new output path')
const {
  url,
  steps,
  fps = 60,
  clock = true,
} = JSON.parse(readFileSync(plan, 'utf8'))
if (
  !/^https?:$/.test(new URL(url).protocol) ||
  ![30, 60].includes(fps) ||
  !steps?.length
)
  throw Error('Expected HTTP(S) URL, 30 or 60 fps and at least one step')
const browser = await chromium.launch({
  executablePath: process.env.CHROMIUM,
  args: ['--hide-scrollbars'],
})
const ff = spawn(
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
const finished = once(ff, 'close')
ff.stdin.on('error', (e) => console.error(e.message))
let count = 0
try {
  const page = await browser.newPage({
    viewport: { width: 1600, height: 880 },
    deviceScaleFactor: 1.2,
  })
  const cdp = await page.context().newCDPSession(page)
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
  await page.goto(url)
  await settle()
  let pose = { x: 800, y: 440, cx: 800, cy: 440, z: 1 }
  const clamp = (n, lo, hi) => Math.max(lo, Math.min(hi, n))
  for (const step of steps) {
    const frames = Math.round(step.seconds * fps)
    if (!Number.isSafeInteger(frames) || frames < 1)
      throw Error('Each step needs positive seconds')
    const [start, max] = await page.evaluate(() => [
      scrollY,
      Math.max(0, document.documentElement.scrollHeight - innerHeight),
    ])
    const end =
      step.scroll === 'bottom' ? max : clamp(step.scroll ?? start, 0, max)
    const next = { ...pose }
    if (step.wide) Object.assign(next, { cx: 800, cy: 440, z: 1 })
    if (step.target) {
      const el = page.locator(step.target)
      const box = await el.boundingBox({ timeout: 5000 })
      if (!box) throw Error('Hidden target: ' + step.target)
      const x = box.x + box.width / 2,
        y = box.y + box.height / 2 + start - end
      if (x < 0 || x >= 1600 || y < 0 || y >= 880)
        throw Error('Scroll to ' + step.target + ' first')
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
    } else if (step.click || step.zoom)
      throw Error('click and zoom require a target')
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
      if (clock)
        await page.clock.runFor(
          Math.round(((count + 1) * 1000) / fps) -
            Math.round((count * 1000) / fps),
        )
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
      count++
    }
    pose = next
    if (step.click) {
      const hit = await page
        .locator(step.target)
        .evaluate(
          (el, { x, y }) => el.contains(document.elementFromPoint(x, y)),
          pose,
        )
      if (!hit) throw Error('Click target moved or is covered')
      await page.mouse.click(pose.x, pose.y)
      if (step.expectURL)
        await page.waitForURL(step.expectURL, { timeout: 10000 })
      await settle()
    }
  }
} finally {
  ff.stdin.end()
  await browser.close()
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
