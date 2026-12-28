import { createCanvas, loadImage } from '@napi-rs/canvas'
const W = 1920,
  H = 1080,
  w = 1640,
  h = 902,
  l = 140,
  top = 110
let canvas = createCanvas(W, H),
  ctx = canvas.getContext('2d')
let base = createCanvas(W, H),
  g = base.getContext('2d')
function rect(c, x, y, w, h, r) {
  c.beginPath()
  c.roundRect(x, y, w, h, r)
}
g.fillStyle = '#e4e3df'
g.fillRect(0, 0, W, H)
for (let [blur, y, color] of [
  [55, 19, '#27241b30'],
  [12, 5, '#27241b18'],
]) {
  g.save()
  g.shadowColor = color
  g.shadowBlur = blur
  g.shadowOffsetY = y
  g.fillStyle = '#fafaf9'
  rect(g, l, 66, w, 946, 19)
  g.fill()
  g.restore()
}
g.strokeStyle = '#00000018'
g.lineWidth = 1
g.stroke()
g.fillStyle = '#b9b9b5'
for (let x of [164, 183, 202]) {
  g.beginPath()
  g.arc(x, 88, 5.3, 0, Math.PI * 2)
  g.fill()
}
g.font = '500 16px Inter'
g.textAlign = 'center'
g.fillStyle = '#595a55'
g.strokeStyle = '#898b85'
g.lineWidth = 1.8
g.beginPath()
g.arc(1750, 88, 6.2, -0.95, 4.9)
g.stroke()
g.beginPath()
g.moveTo(1755, 78)
g.lineTo(1755, 84)
g.lineTo(1749, 84)
g.stroke()

export async function render(data, host, { x, y, z, cx, cy }, press) {
  const frame = await loadImage(data)
  const dx = 1.025 * z * (800 - cx),
    dy = 1.025 * z * (440 - cy)
  ctx.drawImage(base, 0, 0)
  ctx.font = g.font
  ctx.textAlign = 'center'
  ctx.fillStyle = '#595a55'
  ctx.fillText(host, 960, 94, 1000)
  ctx.save()
  rect(ctx, l, top, w, h, [0, 0, 19, 19])
  ctx.clip()
  ctx.translate(960 + dx, top + h / 2 + dy)
  ctx.scale(z * 1.025, z * 1.025)
  ctx.translate(-800, -440)
  ctx.imageSmoothingEnabled = true
  ctx.imageSmoothingQuality = 'high'
  ctx.drawImage(frame, 0, 0, 1600, 880)
  ctx.translate(x, y)
  const scale = (0.68 * (1 - 0.19 * press)) / z
  ctx.scale(scale, scale)
  ctx.shadowColor = '#0006'
  ctx.shadowBlur = 2
  ctx.shadowOffsetY = 1
  ctx.beginPath()
  ctx.moveTo(0, 0)
  for (const pair of [
    [1, 26],
    [7, 20],
    [12, 31],
    [17, 29],
    [12, 18],
    [22, 18],
  ])
    ctx.lineTo(...pair)
  ctx.closePath()
  ctx.lineJoin = 'round'
  ctx.strokeStyle = 'white'
  ctx.lineWidth = 3
  ctx.stroke()
  ctx.shadowColor = 'transparent'
  ctx.fillStyle = '#151615'
  ctx.fill()
  ctx.restore()
  return canvas.data()
}
