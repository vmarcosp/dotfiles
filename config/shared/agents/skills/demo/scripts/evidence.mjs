import assert from 'node:assert/strict'
import { execFileSync } from 'node:child_process'
import { appendFileSync, existsSync, renameSync, writeFileSync } from 'node:fs'
import { dirname, resolve } from 'node:path'
import { pathToFileURL } from 'node:url'
import { chromium } from 'playwright'
import { h264, probe } from './media.mjs'

const [, , flow, destination] = process.argv
if (!flow || !destination?.endsWith('.mp4'))
  throw Error('Usage: record evidence flow.mjs output.mp4')
const output = resolve(destination)
const raw = output.slice(0, -4) + '.webm'
const journal = output.slice(0, -4) + '.jsonl'
if ([output, raw, journal].some(existsSync)) throw Error('Choose a new output path')
const { default: run, profile = {} } = await import(pathToFileURL(flow))
assert.equal(typeof run, 'function', 'Export a default QA function')
const viewport = profile.viewport ?? { width: 1280, height: 720 }
// Playwright rounds odd capture sizes down. Keep the entire CSS viewport.
const size = {
  width: viewport.width + (viewport.width % 2),
  height: viewport.height + (viewport.height % 2),
}
writeFileSync(journal, '', { flag: 'wx', mode: 0o600 })
function log(event, data) {
  appendFileSync(journal, JSON.stringify({ time: new Date(), event, data }) + '\n')
}

const browser = await chromium.launch({ executablePath: process.env.CHROMIUM })
try {
  const context = await browser.newContext({
    ...profile,
    viewport,
    recordVideo: { dir: dirname(output), size },
  })
  const page = await context.newPage()
  const video = page.video()
  log('start', {
    browser: browser.version(), viewport, sha: process.env.QA_SHA ?? null,
    isMobile: profile.isMobile ?? false, hasTouch: profile.hasTouch ?? false,
  })
  page.on('pageerror', (error) => log('pageerror', error.name))
  page.on('console', (msg) => {
    if (msg.type() === 'error') log('console.error')
  })
  page.on('requestfailed', (req) => log('requestfailed', req.failure()))
  page.on('response', (res) => {
    if (res.status() >= 400) log('http', res.status())
  })
  const failures = []
  try {
    await run({ page, assert, log })
    log('flow.completed')
  } catch (error) {
    failures.push(error)
    log('flow.failed', { name: error?.name, code: error?.code })
  }
  try {
    await context.close()
    renameSync(await video.path(), raw)
    execFileSync('ffmpeg', [
      '-loglevel', 'error', '-n', '-i', raw,
      ...h264, output,
    ])
    const result = probe(output)
    assert.equal(result.codec_name, 'h264')
    assert.ok(Number(result.nb_read_frames) > 0)
    assert.equal(result.nb_read_frames, probe(raw).nb_read_frames)
    log('recording', result)
    console.log({ raw, output, journal, ...result })
  } catch (error) {
    failures.push(error)
    log('recording.failed', { name: error?.name, code: error?.code, status: error?.status })
  }
  if (failures.length === 1) throw failures[0]
  if (failures.length) throw new AggregateError(failures, 'QA and recording both failed')
} finally {
  await browser.close()
}
