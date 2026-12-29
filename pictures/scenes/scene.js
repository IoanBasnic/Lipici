import { drawAll } from './landscape.js'

drawAll()
await Promise.all([...document.images].map((image) => image.decode()))
await document.fonts.ready
await new Promise((done) => requestAnimationFrame(() => requestAnimationFrame(done)))
document.body.dataset.ready = 'yes'
