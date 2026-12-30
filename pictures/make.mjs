// Photographs all pictures of the README. Usage: node make.mjs [name ...]
import { mkdir, readdir } from 'node:fs/promises'
import { fileURLToPath } from 'node:url'
import { photographAll } from './photograph.mjs'

const here = fileURLToPath(new URL('.', import.meta.url))
const target = fileURLToPath(new URL('../docs/pictures/', import.meta.url))

const card = { width: 1200, height: 720 }
const sizes = {
  icon: { width: 256, height: 256 },
  button: { width: 640, height: 136 },
  hero: { width: 2000, height: 1125 },
  source: card, phone: card, keys: card, links: card, colors: card, languages: card, stay: card, secrets: card,
  settings: { width: 2000, height: 1125 },
  evening: { width: 2000, height: 900 },
  collage: { width: 2000, height: 1100, quality: 86 },
  install: { width: 2000, height: 1125 },
}

const wanted = process.argv.slice(2)
const names = Object.keys(sizes).filter((name) => wanted.length === 0 || wanted.includes(name))
await mkdir(target, { recursive: true })
await photographAll(here, names.map((name) => (
  { scene: `scenes/${name}.html`, file: `${target}${name}.webp`, quality: 87, ...sizes[name] }
)))

const leftOver = (await readdir(target)).filter((file) => !(file.replace('.webp', '') in sizes))
if (leftOver.length > 0) console.log(`Not made by this script: ${leftOver.join(', ')}`)
