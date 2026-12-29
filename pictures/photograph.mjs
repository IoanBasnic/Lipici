// Photographs HTML scenes with a headless Chrome and saves them as WebP with transparent corners.
// It needs nothing but Node 22 or later and Google Chrome.
import { spawn } from 'node:child_process'
import { mkdtemp, readFile, rm, writeFile } from 'node:fs/promises'
import { createServer } from 'node:http'
import { tmpdir } from 'node:os'
import { extname, join, normalize } from 'node:path'

const chromePath = process.env.CHROME ?? '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
const types = { '.html': 'text/html', '.js': 'text/javascript', '.css': 'text/css', '.png': 'image/png', '.svg': 'image/svg+xml' }

/** Serves the scenes on this Mac only. Browsers do not load script modules from plain files. */
async function serve(folder) {
  const server = createServer(async (request, response) => {
    const path = normalize(decodeURIComponent(new URL(request.url, 'http://localhost').pathname))
    try {
      const content = await readFile(join(folder, path))
      response.writeHead(200, { 'content-type': types[extname(path)] ?? 'application/octet-stream' }).end(content)
    } catch {
      response.writeHead(404).end()
    }
  })
  await new Promise((ready) => server.listen(0, '127.0.0.1', ready))
  return { server, address: `http://127.0.0.1:${server.address().port}` }
}

/** Starts a Chrome with an empty profile, so nothing of yours is used or changed. */
async function startChrome() {
  const profile = await mkdtemp(join(tmpdir(), 'lipici-pictures-'))
  const chrome = spawn(chromePath, [
    '--headless=new', '--remote-debugging-port=0', `--user-data-dir=${profile}`, '--force-color-profile=srgb',
    '--hide-scrollbars', '--no-first-run', '--no-default-browser-check', '--disable-extensions', 'about:blank',
  ], { stdio: ['ignore', 'ignore', 'pipe'] })

  const address = await new Promise((found, failed) => {
    let output = ''
    chrome.stderr.on('data', (data) => {
      output += data
      const match = output.match(/ws:\/\/\S+/)
      if (match) found(match[0])
    })
    chrome.on('exit', () => failed(new Error(`Chrome did not start:\n${output}`)))
  })
  const stop = async () => {
    const ended = new Promise((done) => chrome.on('exit', done))
    chrome.kill()
    await ended
    await rm(profile, { recursive: true, force: true, maxRetries: 5, retryDelay: 200 })
  }
  return { address, stop }
}

/** Speaks the Chrome DevTools protocol. */
async function connect(address) {
  const socket = new WebSocket(address)
  await new Promise((open, failed) => { socket.onopen = open; socket.onerror = failed })
  const waiting = new Map()
  let lastId = 0
  socket.onmessage = ({ data }) => {
    const { id, result, error } = JSON.parse(data)
    if (!waiting.has(id)) return
    const { done, failed } = waiting.get(id)
    waiting.delete(id)
    error ? failed(new Error(error.message)) : done(result)
  }
  const send = (method, params = {}, sessionId) => new Promise((done, failed) => {
    waiting.set(++lastId, { done, failed })
    socket.send(JSON.stringify({ id: lastId, method, params, sessionId }))
  })
  return { send, close: () => socket.close() }
}

/**
 * Chrome draws large pages piece by piece, and a photo can be too early.
 * So this takes photos until three in a row are the same.
 */
async function finishedImage(capture, url) {
  let last = ''
  let same = 0
  for (let attempt = 0; attempt < 40; attempt++) {
    const { data } = await capture()
    same = data === last ? same + 1 : 0
    if (same === 2) return Buffer.from(data, 'base64')
    last = data
    await new Promise((done) => setTimeout(done, 80))
  }
  throw new Error(`${url}: the picture never came to rest.`)
}

/** Takes one picture. A scene says that it is ready by setting `document.body.dataset.ready`. */
async function photograph(send, url, { width, height, quality }) {
  const { targetId } = await send('Target.createTarget', { url: 'about:blank' })
  const { sessionId } = await send('Target.attachToTarget', { targetId, flatten: true })
  const page = (method, params) => send(method, params, sessionId)
  await page('Emulation.setDeviceMetricsOverride', { width, height, deviceScaleFactor: 1, mobile: false })
  await page('Emulation.setDefaultBackgroundColorOverride', { color: { r: 0, g: 0, b: 0, a: 0 } })
  await page('Page.navigate', { url })

  const { result } = await page('Runtime.evaluate', {
    awaitPromise: true,
    expression: `new Promise((done) => {
      const start = Date.now()
      const check = () => {
        if (document.body?.dataset.ready) return done('ready')
        if (Date.now() - start > 15000) return done('The scene was not ready after 15 seconds.')
        setTimeout(check, 30)
      }
      check()
    })`,
  })
  if (result.value !== 'ready') throw new Error(`${url}: ${result.value}`)
  const image = await finishedImage(() => page('Page.captureScreenshot', { format: 'webp', quality }), url)
  await send('Target.closeTarget', { targetId })
  return image
}

/** Photographs all pictures, a few at a time. Each one is { scene, file, width, height, quality }. */
export async function photographAll(folder, pictures) {
  const { server, address } = await serve(folder)
  const chrome = await startChrome()
  const { send, close } = await connect(chrome.address)
  try {
    const queue = [...pictures]
    const work = async () => {
      for (let picture = queue.shift(); picture; picture = queue.shift()) {
        const image = await photograph(send, `${address}/${picture.scene}`, picture)
        await writeFile(picture.file, image)
        console.log(`${picture.file.split('/').pop().padEnd(22)} ${picture.width} × ${picture.height}  ${Math.round(image.length / 1024)} KB`)
      }
    }
    await Promise.all([work(), work(), work()])
  } finally {
    close()
    await chrome.stop()
    server.close()
  }
}
