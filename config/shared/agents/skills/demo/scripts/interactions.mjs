const object = (v) => v !== null && typeof v === 'object' && !Array.isArray(v)
const text = (v) => typeof v === 'string' && v.trim().length > 0
const point = (v) =>
  Array.isArray(v) &&
  v.length === 2 &&
  v.every(Number.isFinite) &&
  v[0] >= 0 &&
  v[0] < 1600 &&
  v[1] >= 0 &&
  v[1] < 880

// Validate every step before the first browser action, including in rehearsal.
export function validate(steps, fps, settings) {
  for (const [store, values] of Object.entries(settings)) {
    if (
      !object(values) ||
      Object.entries(values).some(
        ([key, value]) =>
          !text(key) ||
          typeof value !== 'string' ||
          /password|secret|token|credential|authorization|api[_-]?key|__proto__/i.test(
            key,
          ),
      )
    )
      throw Error(store + ' requires non-sensitive string preferences')
  }
  let previousPoint
  for (const [i, step] of steps.entries()) {
    function fail(message) {
      throw Error('Step ' + (i + 1) + ': ' + message)
    }
    if (!object(step)) fail('Expected an object')
    const frames = Math.round(step.seconds * fps)
    if (
      typeof step.seconds !== 'number' ||
      !Number.isSafeInteger(frames) ||
      frames < 1
    )
      fail('Each step needs positive seconds')
    for (const key of ['target', 'frame', 'press', 'expectURL'])
      if (key in step && !text(step[key])) fail('Expected nonempty ' + key)
    for (const key of ['click', 'wide', 'drag'])
      if (
        key in step &&
        typeof step[key] !== 'boolean' &&
        !(key === 'drag' && object(step.drag))
      )
        fail('Invalid ' + key)
    if (
      'scroll' in step &&
      step.scroll !== 'bottom' &&
      !Number.isFinite(step.scroll)
    )
      fail('Invalid scroll')
    if ('zoom' in step && !(Number.isFinite(step.zoom) && step.zoom > 0))
      fail('Invalid zoom')
    if ((step.click || step.zoom) && !step.target)
      fail('click and zoom require a target')
    if (
      'point' in step &&
      (!point(step.point) || step.target || 'scroll' in step)
    )
      fail('Expected a viewport point separate from target and scroll')
    if (step.drag) {
      if (step.target || 'scroll' in step || step.press || 'type' in step)
        fail('Use a separate drag step')
      if (step.drag === true) {
        if (!previousPoint || !step.point)
          fail('Drag needs a previous point and destination')
      } else if (step.point || !point(step.drag.from) || !point(step.drag.to))
        fail('Drag requires viewport points from and to')
      const from = step.drag.from ?? previousPoint
      const to = step.drag.to ?? step.point
      if (Math.hypot(to[0] - from[0], to[1] - from[1]) < 1)
        fail('Drag needs distinct points at least one CSS pixel apart')
    }
    if (
      'type' in step &&
      (typeof step.type !== 'string' ||
        !step.type.length ||
        step.target ||
        step.point)
    )
      fail('Type into a focused editor in a separate step')
    if (step.press && step.click) fail('Use a separate key press')
    if (step.frame && !step.target) fail('frame requires target')
    if ('expect' in step && !text(step.expect)) {
      const check = step.expect
      if (
        !object(check) ||
        !text(check.selector) ||
        ('frame' in check && !text(check.frame)) ||
        ('state' in check &&
          !['visible', 'hidden', 'attached', 'detached'].includes(check.state))
      )
        fail('Invalid expect selector or state')
    }
    if (step.point || step.drag) previousPoint = step.point ?? step.drag.to
    else if (step.target) previousPoint = undefined
  }
}

export async function seed(page, url, settings) {
  await page.addInitScript(
    ({ origin, preferences, sessionStorage: session }) => {
      if (window !== window.top || location.origin !== origin) return
      for (const [key, value] of Object.entries(preferences))
        localStorage.setItem(key, value)
      for (const [key, value] of Object.entries(session))
        sessionStorage.setItem(key, value)
    },
    { origin: new URL(url).origin, ...settings },
  )
}

export async function checkHit(page, step, target, pose) {
  let point = pose
  if (step.frame) {
    point = await page.locator(step.frame).evaluate((frame, { x, y }) => {
      if (document.elementFromPoint(x, y) !== frame) return null
      // Only translate coordinates when both documents use the same CSS pixel grid.
      for (let node = frame; node; node = node.parentElement) {
        const style = getComputedStyle(node)
        const matrix =
          style.transform === 'none'
            ? new DOMMatrix()
            : new DOMMatrix(style.transform)
        if (
          !matrix.is2D ||
          matrix.a !== 1 ||
          matrix.b !== 0 ||
          matrix.c !== 0 ||
          matrix.d !== 1 ||
          !['none', '1'].includes(style.scale) ||
          style.rotate !== 'none' ||
          Number(style.zoom) !== 1
        )
          return { unsupported: true }
      }
      const rect = frame.getBoundingClientRect()
      const style = getComputedStyle(frame)
      return {
        x: x - rect.left - frame.clientLeft - parseFloat(style.paddingLeft),
        y: y - rect.top - frame.clientTop - parseFloat(style.paddingTop),
      }
    }, pose)
    if (point?.unsupported) throw Error('Unsupported iframe transform or zoom')
  }
  if (
    !point ||
    !(await target.evaluate(
      (el, { x, y }) => el.contains(document.elementFromPoint(x, y)),
      point,
    ))
  )
    throw Error('Click target moved or is covered')
}

// A drag has coordinate endpoints, so inspect the actual hit instead of a locator.
export async function checkDragHit(page, pose) {
  const safe = await page.evaluate(({ x, y }) => {
    const interactive = [
      'a[href], area[href], button, input, select, textarea, label, summary',
      'iframe, frame, object, embed, audio[controls], video[controls]',
      ...[
        'button', 'link', 'checkbox', 'radio', 'switch', 'menuitem',
        'menuitemcheckbox', 'menuitemradio', 'option', 'tab', 'combobox',
        'textbox', 'searchbox', 'slider', 'spinbutton',
      ].map((role) => `[role~="${role}"]`),
    ].join(', ')
    let hit = document.elementFromPoint(x, y)
    if (!hit) return false
    while (hit.shadowRoot) {
      const inner = hit.shadowRoot.elementFromPoint(x, y)
      if (!inner || inner === hit) break
      hit = inner
    }
    for (
      let node = hit;
      node;
      node = node.parentElement ?? node.getRootNode().host
    ) {
      const style = getComputedStyle(node)
      if (
        node.matches(interactive) ||
        node.isContentEditable ||
        style.visibility !== 'visible' ||
        Number(style.opacity) === 0
      )
        return false
    }
    return true
  }, pose)
  if (!safe)
    throw Error('Drag endpoint hits an interactive, hidden or transparent element')
}

// Even a long drag on one element can emit a native click. Suppress that event
// before page handlers see it, while preserving native pointer and mouse events.
export async function installDragGuard(page) {
  await page.addInitScript(() => {
    let dragging = false
    window.addEventListener('demo-recorder-drag', (event) => {
      dragging = event.detail
    })
    window.addEventListener(
      'click',
      (event) => {
        if (!dragging || !event.isTrusted) return
        event.preventDefault()
        event.stopImmediatePropagation()
      },
      true,
    )
  })
}

export async function setDragging(page, dragging) {
  await page.evaluate((dragging) => {
    window.dispatchEvent(new CustomEvent('demo-recorder-drag', { detail: dragging }))
  }, dragging)
}

export function typer(page, value) {
  const segments = new Intl.Segmenter(undefined, { granularity: 'grapheme' })
  const chars = Array.from(segments.segment(value), ({ segment }) => segment)
  let typed = 0
  return async (t) => {
    const until = Math.round(chars.length * t)
    if (until === typed) return
    const focused = await Promise.all(
      page.frames().map((frame) =>
        frame.evaluate(() => {
          const el = document.activeElement
          return (
            document.hasFocus() &&
            (el?.isContentEditable ||
              el?.matches(
                'textarea:enabled:read-write, input:enabled:read-write:not([type=password])',
              ))
          )
        }),
      ),
    )
    if (!focused.some(Boolean))
      throw Error('Type needs a focused editable field')
    await page.keyboard.insertText(chars.slice(typed, until).join(''))
    typed = until
  }
}
