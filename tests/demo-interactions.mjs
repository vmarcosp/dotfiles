// Run with node tests/demo-interactions.mjs. Set DEMO_OUTPUT to retain the clips.
import assert from 'node:assert/strict'
import { execFile } from 'node:child_process'
import { once } from 'node:events'
import {
  mkdtempSync,
  readdirSync,
  readFileSync,
  statSync,
  symlinkSync,
  mkdirSync,
  writeFileSync,
  existsSync,
  rmSync,
} from 'node:fs'
import { createServer } from 'node:http'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { promisify } from 'node:util'

const exec = promisify(execFile)
const temp = mkdtempSync(join(tmpdir(), 'demo-'))
const output = process.env.DEMO_OUTPUT || temp
const record = join(
  import.meta.dirname,
  '../config/shared/agents/skills/demo/scripts/record',
)
const plan = join(temp, 'plan.json')
const message = 'Ship it, José! 👩🏽‍💻'
const style = `<meta charset=utf-8><style>
  body { margin:0; background:#f2f6fb; font:32px sans-serif; color:#102649 }
  main { margin:120px auto; width:1080px }
  h1 { margin-bottom:24px; font-size:62px }
  iframe { width:1020px; height:120px; border:30px solid white; border-radius:24px }
  textarea { font:inherit; padding:20px; width:100%; height:120px }
  button { margin:40px; background:#123773; color:white; border:0; font:inherit }
  aside { position:fixed; inset:0; background:silver }
  canvas { background:white; border-radius:24px }
  strong { display:block; color:#08785d; margin-top:32px }
</style>`

function fixture(path) {
  if (path === '/startup')
    return `<button hidden onclick="this.textContent='Saved'">Save</button>
      <script>setTimeout(() => document.querySelector('button').hidden = false, 1200)</script>`
  if (path === '/slow-link')
    return `<a href="/slow" onclick="event.preventDefault();fetch('/network').then(()=>location.href='/slow')">Go slow</a>`
  if (path === '/slow')
    return '<h1 hidden>Loaded</h1><script>setTimeout(()=>document.querySelector("h1").hidden=false,250)</script>'
  if (path === '/hidden')
    return '<h1 style="visibility:hidden">Hidden</h1>'
  if (path.startsWith('/drag-hit'))
    return `<style>div, button { position:absolute; left:50px; top:50px; width:200px; height:200px; margin:0 }</style>
      <button onclick="document.body.id='clicked'">Unsafe</button>
      ${path === '/drag-hit-overlay' ? '<div style="opacity:0"></div>' : ''}`
  if (path === '/generic-drag')
    return `<style>main { position:absolute; inset:50px; background:silver }</style>
      <main tabindex="0"></main><button>Click</button>
      <script>
        window.addEventListener('click', () => document.body.id='clicked', true)
        const surface = document.querySelector('main')
        surface.onpointerup = e => { if (e.isTrusted) surface.id='dragged' }
        document.querySelector('button').onclick = () => document.body.id='clicked'
      </script>`
  if (path === '/canvas')
    return `${style}
    <main><h1>Sketch a route</h1>Drag between the stops to connect them.
    <p><canvas width="1080" height="340"></canvas></p><strong></strong></main>
    <script>
      const c = document.querySelector('canvas'), ctx = c.getContext('2d')
      const points = [[440,470],[800,580],[1160,470]]
      ctx.translate(-c.offsetLeft, -c.offsetTop)
      ctx.lineWidth = 16
      ctx.strokeStyle = ctx.fillStyle = '#08785d'
      for (const [x,y] of points) {
        ctx.beginPath(); ctx.arc(x,y,24,0,7); ctx.fill()
      }
      let leg = 0, moves, start
      const at = (e, i) => e.clientX === points[i][0] && e.clientY === points[i][1]
      c.onpointerdown = e => {
        if (!e.isTrusted || !at(e, leg)) return
        moves = 0; start = Date.now()
        ctx.beginPath(); ctx.moveTo(e.clientX,e.clientY)
      }
      c.onpointermove = e => {
        if (e.buttons !== 1 || !e.isTrusted) return
        moves++; ctx.lineTo(e.clientX,e.clientY); ctx.stroke()
      }
      c.onpointerup = e => {
        if (!e.isTrusted || !at(e, leg+1) || moves < 15 || Date.now()-start !== 800) return
        document.querySelector('strong').textContent = ++leg === 2 ? 'Route complete' : 'One stop left'
      }
    </script>`
  if (path === '/other')
    return `<script>
    if(!localStorage.theme && !sessionStorage.mode) document.documentElement.id='clean'
  </script>`
  if (path.startsWith('/child'))
    return `${style}
    <button>Add comment</button>${path === '/child-cover' ? '<aside></aside>' : ''}
    <script>
      if (!localStorage.theme && !sessionStorage.mode) {
        document.querySelector('button').onclick = e => {
          if (e.isTrusted) parent.postMessage('compose','${url}')
        }
      }
    </script>`
  return `${style}
    <script>
      const ready = localStorage.theme === 'blue' && sessionStorage.mode === 'review'
    </script>
    <main><h1>Design review</h1><p>Spring collection &nbsp; / &nbsp; Final draft</p>
      <iframe style="${path === '/scaled' ? 'transform:scale(.8)' : 'transform:translateX(10px)'}" src="${other}/child${path === '/inner' ? '-cover' : ''}"></iframe>
      <p><textarea placeholder="Write a comment" hidden></textarea></p><strong></strong>
      <a hidden href="${other}/other">Continue</a>
    </main>${path === '/outer' ? '<aside></aside>' : ''}
    <script>
      const field = document.querySelector('textarea')
      let ticks = [], sent = false
      onmessage = e => {
        if (ready && e.origin === '${other}' && e.data === 'compose') field.hidden = false
      }
      field.oninput = e => { if (e.isTrusted) ticks.push([Date.now(),e.data]) }
      field.onkeydown = e => {
        if (!e.isTrusted) return
        if (sent && e.key === 'Escape') document.querySelector('a').hidden = false
        if (e.ctrlKey && e.key === 'Enter' && field.value === '${message}' &&
            ticks.length === 16 && ticks.at(-1)[0]-ticks[0][0] >= 1400 &&
            ticks.at(-1)[1] === '👩🏽‍💻' && ticks[12][1] === 'é') {
          sent = true
          document.querySelector('strong').textContent = 'Comment posted'
        }
      }
    </script>`
}

async function listen() {
  const server = createServer((req, res) => {
    res.setHeader('Content-Type', 'text/html; charset=utf-8')
    if (req.url.startsWith('/fail?')) req.socket.destroy()
    else if (req.url === '/network') setTimeout(() => res.end('ok'), 250)
    else res.end(fixture(req.url))
  })
  server.listen(0, '127.0.0.1')
  await once(server, 'listening')
  return [server, 'http://127.0.0.1:' + server.address().port]
}
const [main, url] = await listen()
const [child, other] = await listen()
const click = {
  seconds: 0.6,
  frame: 'iframe',
  target: 'button',
  click: true,
  expect: 'textarea',
}
const comments = {
  url,
  fps: 30,
  preferences: { theme: 'blue' },
  sessionStorage: { mode: 'review' },
  steps: [
    { seconds: 0.4, expect: { frame: 'iframe', selector: 'button' } },
    click,
    { seconds: 0.6, target: 'textarea', click: true },
    {
      seconds: 1.6,
      type: message,
      press: 'Control+Enter',
      expect: 'strong:has-text("Comment posted")',
    },
    { seconds: 0.2, press: 'Escape', expect: 'a' },
    { seconds: 1 },
  ],
}
const canvas = {
  url: url + '/canvas',
  fps: 30,
  steps: [
    { seconds: 0.6, point: [440, 470] },
    {
      seconds: 0.8,
      point: [800, 580],
      drag: true,
      expect: 'strong:has-text("One stop left")',
    },
    {
      seconds: 0.8,
      drag: { from: [800, 580], to: [1160, 470] },
      expect: 'strong:has-text("Route complete")',
    },
    { seconds: 1 },
  ],
}

async function run(data, path, ...options) {
  writeFileSync(plan, JSON.stringify(data))
  const args = path ? [plan, path] : ['--rehearse', plan, ...options]
  const env = path
    ? process.env
    : { ...process.env, PATH: temp + ':' + process.env.PATH }
  const { stdout, stderr } = await exec(record, args, { env, timeout: 80000 })
  for (const value of [message, 'private-preference']) assert(!(stdout + stderr).includes(value))
  console.log(stdout.trim())
  return stdout
}

try {
  mkdirSync(output, { recursive: true })
  for (const bin of ['ffmpeg', 'ffprobe']) {
    writeFileSync(
      join(temp, bin),
      '#!/bin/sh\ntouch "' + temp + '/encoded"\nexit 1\n',
      { mode: 0o755 },
    )
  }
  const hold = { url, steps: [{ seconds: 0.1 }] }
  mkdirSync(join(temp, 'real', 'sub'), { recursive: true })
  mkdirSync(join(temp, 'shots'))
  symlinkSync(join(temp, 'real', 'sub'), join(temp, 'link'))
  await run(hold, null, '--screenshots', temp + '/link/../shots')
  const realShots = join(temp, 'real', 'shots')
  assert.deepEqual(readdirSync(join(temp, 'shots')), [])
  assert.deepEqual(readdirSync(realShots), ['001.png'])
  assert.equal(statSync(realShots).mode & 0o777, 0o700)
  assert.equal(statSync(join(realShots, '001.png')).mode & 0o777, 0o600)
  for (const [badURL, message] of [
    ['invalid-url?record=private-sample', /Expected HTTP\(S\) URL/],
    [url + '/fail?record=private-sample', /Failed to navigate to the initial URL/],
  ]) {
    await assert.rejects(
      run({ ...hold, url: badURL }),
      error => message.test(error.stderr) &&
        !(error.stdout + error.stderr).includes('private-sample'),
    )
  }
  const startup = {
    url: url + '/startup',
    ready: 'button',
    steps: [{ seconds: 0.1, target: 'button', click: true, expect: 'text=Saved' }],
  }
  await run(startup)
  await run({ ...startup, clock: false })
  await assert.rejects(run({ ...startup, ready: true }), /nonempty ready/)
  await assert.rejects(run({ ...startup, ready: '#missing' }), /Timed out waiting for ready/)
  const shots = join(temp, 'screenshots')
  const preview = { ...comments, preferences: { theme: 'blue', sample: 'private-preference' } }
  await run(preview, null, '--screenshots', shots)
  assert.equal(statSync(shots).mode & 0o777, 0o700)
  assert.deepEqual(readdirSync(shots).sort(), ['001.png', '002.png', '003.png', '004.png', '005.png', '006.png'])
  for (const name of readdirSync(shots)) {
    const file = join(shots, name)
    assert.equal(statSync(file).mode & 0o777, 0o600)
    assert.equal(readFileSync(file).readUInt32BE(), 0x89504e47)
  }
  await assert.rejects(run(preview, null, '--screenshots', shots), /EEXIST/)
  const partial = join(temp, 'partial')
  await assert.rejects(
    run({ ...preview, steps: [...preview.steps.slice(0, 3),
      { seconds: 1, type: message, expect: 'text=' + message + ' private-preference' },
    ] }, null, '--screenshots', partial),
    error => /TimeoutError/.test(error.stderr) && !error.stderr.includes(message) &&
      !error.stderr.includes('private-preference'),
  )
  assert.equal(readdirSync(partial).length, 3)
  for (const [name, data, frames] of [
    ['comments', comments, 132],
    ['canvas', canvas, 96],
  ]) {
    assert.match(await run(data), new RegExp(frames + ' frames'))
    const path = join(output, name + '.mp4')
    await run(data, path)
    const { stdout } = await exec('ffprobe', [
      '-v',
      'error',
      '-count_frames',
      '-show_entries',
      'stream=nb_read_frames',
      '-of',
      'csv=p=0',
      path,
    ])
    assert.equal(Number(stdout), frames)
  }
  await run({
    ...comments,
    steps: [
      ...comments.steps,
      {
        seconds: 0.1,
        target: 'a',
        click: true,
        expectURL: '**/other',
        expect: '#clean',
      },
    ],
  })
  await run({
    url,
    steps: [
      { seconds: 0.1, target: 'h1', zoom: 1.2 },
      { seconds: 0.1, wide: true },
      {
        seconds: 0.1,
        scroll: 'bottom',
        expect: { selector: 'textarea', state: 'hidden' },
      },
    ],
  })
  await run({
    url: url + '/slow-link',
    steps: [{ seconds: 0.3, target: 'a', click: true, expectURL: '**/slow', expect: 'h1' }],
  })
  await assert.rejects(
    run({ url: url + '/hidden', steps: [{ seconds: 0.1, target: 'h1', zoom: 1.2 }] }),
    /Hidden target/,
  )
  for (const path of ['/drag-hit', '/drag-hit-overlay']) {
    for (const [from, to] of [
      [[100, 100], [210, 210]],
      [[300, 300], [100, 100]],
      [[100, 100], [300, 300]],
      [[100, 100], [100, 100]],
    ]) {
      for (const steps of [
        [{ seconds: 0.1, drag: { from, to } }],
        [{ seconds: 0.1, point: from }, { seconds: 0.1, point: to, drag: true }],
      ]) {
        await assert.rejects(
          run({ url: url + path, steps }),
          /Drag endpoint|Drag needs distinct points/,
        )
      }
    }
  }
  await run({
    url: url + '/generic-drag',
    steps: [
      { seconds: 0.1, drag: { from: [100, 100], to: [210, 210] }, expect: '#dragged' },
      { seconds: 0.1, expect: { selector: '#clicked', state: 'hidden' } },
      { seconds: 0.1, target: 'button', click: true, expect: '#clicked' },
    ],
  })
  for (const [path, error] of [
    ['/outer', /covered/],
    ['/inner', /covered/],
    ['/scaled', /Unsupported iframe/],
  ]) {
    await assert.rejects(
      run({ ...comments, url: url + path, steps: [click] }),
      error,
    )
  }
  for (const [step, error] of [
    [{ point: [1600, 20] }, /viewport point/],
    [{ point: [1, 2], drag: true }, /previous point/],
    [{ drag: { from: [0, 0], to: [1, -1] } }, /from and to/],
    [{ point: [1, 2], click: true }, /require a target/],
    [{ type: 'x' }, /focused editable/],
    [{ expect: { selector: 'h1', state: 'hidden' } }, /TimeoutError/],
  ])
    await assert.rejects(
      run({ url, steps: [{ seconds: 0.1, ...step }] }),
      error,
    )
  for (const preferences of [{ theme: 42 }, { token: 'redacted' }])
    await assert.rejects(run({ ...comments, preferences }), /non-sensitive/)
  assert(!existsSync(join(temp, 'encoded')))
  console.log('Demo interactions passed')
} finally {
  main.close()
  child.close()
  rmSync(temp, { recursive: true, force: true })
}
