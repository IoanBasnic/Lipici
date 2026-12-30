// Draws a mountain landscape in the haze on a canvas, at any time of the day.
// Everything is calculated from a seed, so a picture looks the same every time.

/** The colours of the day. `far` and `near` are the first and the last row of mountains. */
const times = {
  dawn: {
    sky: ['#34437c', '#8079b4', '#eaa5ab', '#ffd3a6'], haze: '#ffd9bd', far: '#c39ab8', near: '#2b2c55',
    sun: { color: '#fff0cf', glow: '#ffb27a', radius: 0.035 },
  },
  morning: {
    sky: ['#5b9fd8', '#98c9ea', '#d9e9ee', '#fdeccb'], haze: '#f6efdf', far: '#a3bdd2', near: '#27506a',
    sun: { color: '#fffbe6', glow: '#ffe6a3', radius: 0.035 },
  },
  midmorning: {
    sky: ['#4d9ada', '#8dc4ec', '#cde5f0', '#f7f0d8'], haze: '#f3f1e3', far: '#a0c0d6', near: '#23556b',
    sun: { color: '#fffef0', glow: '#ffefb6', radius: 0.034 }, clouds: 3,
  },
  forenoon: {
    sky: ['#3f93dc', '#7fbeed', '#bfe0f3', '#eaf5f4'], haze: '#eaf4f4', far: '#9dc3da', near: '#1f5a6b',
    sun: { color: '#ffffff', glow: '#fff6cf', radius: 0.032 }, clouds: 5,
  },
  noon: {
    sky: ['#2a86d8', '#5fb1ea', '#a5d7f2', '#def1f4'], haze: '#dcf0ee', far: '#8fc3cf', near: '#1d5f54',
    sun: { color: '#ffffff', glow: '#fffbe0', radius: 0.03 }, clouds: 7,
  },
  afternoon: {
    sky: ['#4d9ad0', '#93c7dc', '#dbe6cf', '#fbe7b6'], haze: '#f7ecca', far: '#a9c3b8', near: '#2f5a49',
    sun: { color: '#fffdf0', glow: '#ffe79c', radius: 0.034 }, clouds: 4,
  },
  late: {
    sky: ['#6b9dc6', '#b3cdc9', '#ffe2a6', '#ffd48e'], haze: '#ffe3b0', far: '#d8b39a', near: '#4a4060',
    sun: { color: '#fffbe6', glow: '#ffdc86', radius: 0.038 }, clouds: 2,
  },
  golden: {
    sky: ['#e2875a', '#f7ab62', '#ffcd7c', '#ffe9b4'], haze: '#ffe3a8', far: '#e3a274', near: '#5b2c3c',
    sun: { color: '#fffbe3', glow: '#ffd873', radius: 0.042 },
  },
  sunset: {
    sky: ['#5a4389', '#c0608f', '#f98a68', '#ffc873'], haze: '#ffc68a', far: '#d17a83', near: '#3d2148',
    sun: { color: '#fff1c4', glow: '#ff9a55', radius: 0.05 },
  },
  dusk: {
    sky: ['#251f58', '#5b3f93', '#b85f9d', '#f49a86'], haze: '#e79aa0', far: '#8c5a97', near: '#1d1440',
    stars: 60,
  },
  night: {
    sky: ['#050a22', '#0e1a44', '#22356f', '#41568f'], haze: '#4c629b', far: '#33477f', near: '#060a1f',
    stars: 260, sun: { color: '#fdf8e6', glow: '#8ea6e6', radius: 0.03, ridge: 0.2 },
  },
}

/** Random numbers that are the same for the same seed. */
function randomFrom(seed) {
  let state = seed * 0x9e3779b9
  return () => {
    state = (state + 0x6d2b79f5) | 0
    let t = Math.imul(state ^ (state >>> 15), 1 | state)
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296
  }
}

const channels = (hex) => [1, 3, 5].map((i) => parseInt(hex.slice(i, i + 2), 16))
const mix = (from, to, amount) => {
  const [a, b] = [channels(from), channels(to)]
  return '#' + a.map((v, i) => Math.round(v + (b[i] - v) * amount).toString(16).padStart(2, '0')).join('')
}
const withAlpha = (hex, alpha) => `rgba(${channels(hex).join(',')},${alpha})`

/** A mountain ridge: several waves with sharp tops, each one finer than the one before. */
function makeRidge(random, { peaks, detail, sharpness }) {
  const waves = Array.from({ length: detail }, (_, i) => {
    const points = Array.from({ length: Math.ceil(peaks * 2 ** i) + 3 }, random)
    return { points, scale: peaks * 2 ** i, height: 0.48 ** i }
  })
  const total = waves.reduce((sum, wave) => sum + wave.height, 0)
  return (x) => {
    let height = 0
    for (const { points, scale, height: share } of waves) {
      const position = x * scale
      const index = Math.floor(position)
      const t = position - index
      const smooth = t * t * (3 - 2 * t)
      const value = points[index] + (points[index + 1] - points[index]) * (sharpness * t + (1 - sharpness) * smooth)
      height += (1 - Math.abs(2 * value - 1)) * share
    }
    return height / total
  }
}

/**
 * Options:
 *   time     one of the times above
 *   seed     another seed gives other mountains
 *   horizon  where the last mountains start, from 0 (top) to 1 (bottom)
 *   sun      { x, y } from 0 to 1. At night it is the moon
 *   trees    false for a scene without trees
 */
export function drawLandscape(canvas, { time, seed = 1, horizon = 0.5, sun = { x: 0.7, y: 0.4 }, trees = true }) {
  const { width, height } = canvas
  const context = canvas.getContext('2d')
  const random = randomFrom(seed)
  const colors = times[time]

  const sky = context.createLinearGradient(0, 0, 0, height * (horizon + 0.2))
  colors.sky.forEach((color, i) => sky.addColorStop(i / (colors.sky.length - 1), color))
  context.fillStyle = sky
  context.fillRect(0, 0, width, height)

  drawStars(context, random, colors.stars ?? 0, horizon)
  if (colors.sun) drawSun(context, colors.sun, sun)
  drawClouds(context, random, colors, horizon)
  drawMountains(context, random, colors, { horizon, sun, trees })
}

function drawStars(context, random, count, horizon) {
  const { width, height } = context.canvas
  for (let i = 0; i < count; i++) {
    const y = random() ** 1.4 * height * (horizon + 0.05)
    const size = (0.5 + random() ** 3 * 1.6) * (width / 1400)
    context.fillStyle = `rgba(255,252,240,${(0.25 + random() * 0.65) * (1 - y / (height * (horizon + 0.12)))})`
    context.beginPath()
    context.arc(random() * width, y, size, 0, 2 * Math.PI)
    context.fill()
  }
}

function drawSun(context, { color, glow, radius }, { x, y }) {
  const { width, height } = context.canvas
  const [cx, cy, size] = [x * width, y * height, radius * width]
  for (const [reach, alpha] of [[14, 0.5], [5, 0.55], [2.2, 0.6]]) {
    const light = context.createRadialGradient(cx, cy, size * 0.6, cx, cy, size * reach)
    light.addColorStop(0, withAlpha(glow, alpha))
    light.addColorStop(1, withAlpha(glow, 0))
    context.fillStyle = light
    context.fillRect(0, 0, width, height)
  }
  context.fillStyle = color
  context.beginPath()
  context.arc(cx, cy, size, 0, 2 * Math.PI)
  context.fill()
}

/** Long, flat clouds. Some scenes also have a few round ones. */
function drawClouds(context, random, colors, horizon) {
  const { width, height } = context.canvas
  context.save()
  context.filter = `blur(${width / 90}px)`
  for (let i = 0; i < 6; i++) {
    context.fillStyle = withAlpha(colors.haze, 0.10 + random() * 0.16)
    context.beginPath()
    context.ellipse(
      random() * width, (0.12 + random() * 0.75) * horizon * height,
      (0.12 + random() * 0.2) * width, (0.008 + random() * 0.016) * height, 0, 0, 2 * Math.PI,
    )
    context.fill()
  }
  context.filter = `blur(${width / 260}px)`
  for (let i = 0; i < (colors.clouds ?? 0); i++) {
    const [x, y, size] = [random() * width, (0.08 + random() * 0.5) * horizon * height, (0.02 + random() * 0.03) * width]
    context.fillStyle = `rgba(255,255,255,${0.35 + random() * 0.3})`
    context.beginPath()
    for (let puff = 0; puff < 6; puff++) {
      const offset = (puff - 2.5) * size * 0.62
      context.ellipse(
        x + offset, y - (random() * 0.35 + 0.1) * size * (1 - Math.abs(puff - 2.5) / 4),
        size * 0.55, size * (0.34 - Math.abs(puff - 2.5) * 0.05), 0, 0, 2 * Math.PI,
      )
    }
    context.fill()
  }
  context.restore()
}

function drawMountains(context, random, colors, { horizon, sun, trees }) {
  const { width, height } = context.canvas
  const rows = 6
  for (let row = 0; row < rows; row++) {
    const depth = row / (rows - 1)
    const ridge = makeRidge(random, {
      peaks: 2.2 + depth * 1.4, detail: row < 4 ? 6 : 4, sharpness: 0.85 - depth * 0.45,
    })
    const base = height * (horizon + (1 - horizon) * depth * 0.82)
    const size = height * (0.30 - depth * 0.15)
    const top = (x) => base - ridge(x / width) * size
    const color = mix(colors.far, colors.near, depth ** 0.85)

    // Dark at the top and light at the foot, where the haze lies.
    const fill = context.createLinearGradient(0, base - size, 0, base + height * 0.2)
    fill.addColorStop(0, color)
    fill.addColorStop(0.45, mix(color, colors.haze, 0.10 * (1 - depth)))
    fill.addColorStop(1, mix(color, colors.haze, 0.62 * (1 - depth * 0.75)))
    context.fillStyle = fill
    context.beginPath()
    context.moveTo(0, height)
    for (let x = 0; x <= width; x += 2) context.lineTo(x, top(x))
    context.lineTo(width, height)
    context.fill()

    lightRidge(context, colors, { top, sun, depth })
    if (trees && row >= rows - 2) drawTrees(context, random, { top, color, size: height * (row === rows - 1 ? 0.05 : 0.026) })
    if (row < rows - 1) drawMist(context, colors, base + size * 0.12, depth)
  }
}

/** A thin line of light on the tops, stronger below the sun. */
function lightRidge(context, colors, { top, sun, depth }) {
  if (!colors.sun) return
  const { width } = context.canvas
  const light = context.createRadialGradient(sun.x * width, top(sun.x * width), 0, sun.x * width, top(sun.x * width), width * 0.42)
  light.addColorStop(0, withAlpha(colors.sun.color, (colors.sun.ridge ?? 0.6) * (1 - depth)))
  light.addColorStop(1, withAlpha(colors.sun.color, 0))
  context.strokeStyle = light
  context.lineWidth = width / 700
  context.beginPath()
  for (let x = 0; x <= width; x += 2) context.lineTo(x, top(x) + 1)
  context.stroke()
}

function drawMist(context, colors, y, depth) {
  const { width, height } = context.canvas
  const reach = height * 0.13
  const mist = context.createLinearGradient(0, y - reach, 0, y + reach)
  mist.addColorStop(0, withAlpha(colors.haze, 0))
  mist.addColorStop(0.55, withAlpha(colors.haze, 0.42 * (1 - depth * 0.7)))
  mist.addColorStop(1, withAlpha(colors.haze, 0))
  context.fillStyle = mist
  context.fillRect(0, y - reach, width, 2 * reach)
}

/** Fir trees along a ridge, in loose groups. */
function drawTrees(context, random, { top, color, size }) {
  const { width } = context.canvas
  context.fillStyle = mix(color, '#000000', 0.12)
  let density = random()
  for (let x = -size; x < width + size; x += size * (0.16 + random() * 0.3)) {
    density = Math.min(Math.max(density + (random() - 0.5) * 0.3, 0), 1)
    if (random() > density) continue
    const treeHeight = size * (0.45 + random() * 0.75)
    const foot = top(Math.min(Math.max(x, 0), width)) + size * 0.12
    context.beginPath()
    for (let part = 0; part < 4; part++) {
      const y = foot - treeHeight * (part * 0.23)
      const half = treeHeight * (0.21 - part * 0.042)
      context.moveTo(x - half, y)
      context.lineTo(x, y - treeHeight * 0.36)
      context.lineTo(x + half, y)
    }
    context.fill()
  }
}

/** Draws the landscape that a scene describes in the attributes of its canvas. */
export function drawAll(root = document) {
  for (const canvas of root.querySelectorAll('canvas[data-time]')) {
    const { time, seed, horizon, sun, trees } = canvas.dataset
    const [x, y] = (sun ?? '0.7 0.4').split(' ').map(Number)
    canvas.width = canvas.clientWidth
    canvas.height = canvas.clientHeight
    drawLandscape(canvas, { time, seed: Number(seed ?? 1), horizon: Number(horizon ?? 0.5), sun: { x, y }, trees: trees !== 'no' })
  }
}
