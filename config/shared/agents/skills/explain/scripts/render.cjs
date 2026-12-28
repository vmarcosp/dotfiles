const { chromium } = require('playwright')
const { spawn, execFileSync } = require('node:child_process')
const { once } = require('node:events')
const { createHash } = require('node:crypto')
const { pathToFileURL } = require('node:url')
const assert = require('node:assert/strict')
const fs = require('node:fs')
const path = require('node:path')

const read = name => JSON.parse(fs.readFileSync(name, 'utf8'))
const format = read('format.json')
const { size, fps, feedWidth, language, palette, fonts } = format
const slug = path.basename(path.dirname(process.cwd()))
const preview = process.argv[2] === 'preview'
const output = slug + '.mp4'

async function prepare(page) {
  const hashes = read('font-lock.json')
  for (const file of Object.values(fonts)) {
    const bytes = fs.readFileSync(path.join('fonts', file))
    assert.equal(createHash('sha256').update(bytes).digest('hex'), hashes[file], file)
  }
  await page.goto(pathToFileURL('index.html').href)
  return page.evaluate(async ({ language, palette }) => {
    if (document.documentElement.lang !== language) throw Error('Expected ' + language)
    const style = getComputedStyle(document.documentElement)
    for (const [key, color] of Object.entries(palette)) {
      if (style.getPropertyValue('--' + key).trim() !== color) throw Error('Unexpected ' + key)
    }
    for (const face of document.fonts) await face.load()
    await document.fonts.ready
    if (document.fonts.size < 4) throw Error('Missing Lume fonts')
    if (typeof window.seek !== 'function') throw Error('Missing window.seek')
    window.seek(0)
    return duration
  }, { language, palette })
}

async function sample(capture, count) {
  fs.mkdirSync('preview', { recursive: true })
  for (let i = 0; i < 16; i++) {
    const frame = Math.round((count - 1) * i / 15)
    const bytes = await capture(frame)
    fs.writeFileSync('preview/' + String(i).padStart(2, '0') + '.jpg', bytes)
  }
  execFileSync('ffmpeg', ['-v', 'error', '-y', '-i', 'preview/%02d.jpg',
    '-vf', 'tile=4x4', '-frames:v', '1', '-q:v', '2', 'preview.jpg'])
}

async function encode(capture, count, errors) {
  const temp = '.render-' + process.pid + '.mp4'
  const encoder = spawn('ffmpeg', [
    '-v', 'error', '-y', '-f', 'image2pipe', '-framerate', String(fps), '-c:v', 'mjpeg', '-i', '-', '-an',
    '-vf', 'scale=in_range=full:out_range=tv:out_color_matrix=bt709,format=yuv420p',
    '-colorspace', 'bt709', '-color_primaries', 'bt709', '-color_trc', 'bt709',
    '-c:v', 'libx264', '-threads', '5', '-crf', '15', '-maxrate', '8M', '-bufsize', '12M',
    '-g', String(fps * 2), '-preset', 'fast', '-movflags', '+faststart', temp
  ], { stdio: ['pipe', 'inherit', 'inherit'] })
  const closed = once(encoder, 'close')
  encoder.stdin.on('error', e => errors.push(e.message))
  try {
    for (let i = 0; i < count; i++) {
      const bytes = await capture(i)
      assert.deepEqual(errors, [])
      if (!encoder.stdin.write(bytes)) await once(encoder.stdin, 'drain')
    }
    encoder.stdin.end()
    assert.equal((await closed)[0], 0, 'FFmpeg failed')
    assert.deepEqual(errors, [])
    const probe = JSON.parse(execFileSync('ffprobe', [
      '-v', 'error', '-count_frames', '-show_streams', '-of', 'json', temp
    ]))
    const [v] = probe.streams
    assert.equal(probe.streams.length, 1)
    assert.deepEqual([v.codec_name, v.width, v.height, v.avg_frame_rate, +v.nb_read_frames, v.pix_fmt],
      ['h264', size, size, fps + '/1', count, 'yuv420p'])
    assert(Math.abs(Number(v.duration) - count / fps) < 0.001)
    fs.renameSync(temp, output)
    fs.writeFileSync('verified.json', JSON.stringify(probe, null, 2) + '\n')
  } finally {
    encoder.stdin.destroy()
    if (encoder.exitCode === null) encoder.kill('SIGKILL')
    fs.rmSync(temp, { force: true })
  }
}

async function main() {
  const errors = []
  const width = preview ? feedWidth : size
  let browser, page, session, retries = 2

  async function open() {
    browser = await chromium.launch({
      executablePath: process.env.CHROMIUM,
      args: ['--disable-gpu', '--disable-dev-shm-usage', '--disable-accelerated-2d-canvas']
    })
    page = await browser.newPage({ viewport: { width, height: width }, offline: true })
    page.on('pageerror', e => errors.push(e.message))
    page.on('requestfailed', r => errors.push(r.url().slice(0, 160)))
    const seconds = await prepare(page)
    assert.deepEqual(errors, [])
    session = await page.context().newCDPSession(page)
    return seconds
  }

  async function capture(frame) {
    for (;;) {
      try {
        await page.evaluate(t => { window.seek(t) }, frame / fps)
        const shot = await session.send('Page.captureScreenshot', { format: 'jpeg', quality: 98 })
        return Buffer.from(shot.data, 'base64')
      } catch (error) {
        if (!retries-- || errors.length) throw error
        console.error('Retrying frame', frame, error.message)
        await browser.close().catch(() => {})
        await open()
      }
    }
  }

  try {
    const seconds = await open()
    const count = Math.round(seconds * fps)
    assert(Number.isFinite(seconds) && count > 0, 'Expected a positive duration in seconds')
    if (preview) await sample(capture, count)
    else await encode(capture, count, errors)
    assert.deepEqual(errors, [])
    console.log(path.resolve(preview ? 'preview.jpg' : output))
  } finally {
    await browser?.close()
  }
}
main().catch(error => { console.error(error); process.exitCode = 1 })
