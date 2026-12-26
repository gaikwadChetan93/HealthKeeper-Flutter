// Bundles viewer/main.mjs (three.js, GLTFLoader, OrbitControls, MeshoptDecoder and our code)
// into one classic script, assets/anatomy/viewer.bundle.js, and copies viewer.html next to it.
// A classic script, not a module: the WebView loads it from a file:// URL, where modules
// are blocked.

import { copyFileSync, mkdirSync, statSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { build } from 'esbuild'

const here = dirname(fileURLToPath(import.meta.url))
const out = join(here, '..', '..', 'assets', 'anatomy')

await build({
  entryPoints: [join(here, 'viewer', 'main.mjs')],
  outfile: join(out, 'viewer.bundle.js'),
  bundle: true,
  format: 'iife',
  minify: true,
  target: ['chrome90', 'safari15'],
  legalComments: 'eof',
  logLevel: 'warning',
})
copyFileSync(join(here, 'viewer', 'index.html'), join(out, 'viewer.html'))
console.log(`viewer.bundle.js ${(statSync(join(out, 'viewer.bundle.js')).size / 1e3).toFixed(0)} kB`)

// The original-report viewer: pdf.js, same rules (no network, bytes from the app).
const reportOut = join(here, '..', '..', 'assets', 'report_viewer')
mkdirSync(reportOut, { recursive: true })
await build({
  entryPoints: [join(here, 'report', 'main.mjs')],
  outfile: join(reportOut, 'report.bundle.js'),
  bundle: true,
  format: 'iife',
  minify: true,
  target: ['chrome100', 'safari15'],
  legalComments: 'eof',
  logLevel: 'error',
})
copyFileSync(join(here, 'report', 'index.html'), join(reportOut, 'viewer.html'))
console.log(`report.bundle.js ${(statSync(join(reportOut, 'report.bundle.js')).size / 1e3).toFixed(0)} kB`)

// Licence texts of the bundled libraries, shown on the app's licences page (main.dart).
const licences = join(here, '..', '..', 'assets', 'licenses')
mkdirSync(licences, { recursive: true })
for (const [from, to] of [
  ['three/LICENSE', 'three.txt'],
  ['meshoptimizer/LICENSE.md', 'meshoptimizer.txt'],
  ['pdfjs-dist/LICENSE', 'pdfjs.txt'],
]) {
  copyFileSync(join(here, 'node_modules', from), join(licences, to))
}
