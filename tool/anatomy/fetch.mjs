// Downloads the pinned upstream files (sources.json) into .cache/, checking each sha256.
// A file already in .cache/ with the right hash is not downloaded again.

import { createHash } from 'node:crypto'
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'

const here = dirname(fileURLToPath(import.meta.url))
const cache = join(here, '.cache')
const { files } = JSON.parse(readFileSync(join(here, 'sources.json'), 'utf8'))
mkdirSync(cache, { recursive: true })

const sha256 = (buf) => createHash('sha256').update(buf).digest('hex')

for (const f of files) {
  const path = join(cache, f.name)
  if (existsSync(path) && sha256(readFileSync(path)) === f.sha256) {
    console.log(`ok      ${f.name}`)
    continue
  }
  const res = await fetch(f.url)
  if (!res.ok) throw new Error(`${f.name}: HTTP ${res.status}`)
  const buf = Buffer.from(await res.arrayBuffer())
  const got = sha256(buf)
  if (got !== f.sha256) throw new Error(`${f.name}: sha256 ${got}, expected ${f.sha256}`)
  writeFileSync(path, buf)
  console.log(`fetched ${f.name} (${(buf.length / 1e6).toFixed(1)} MB)`)
}
