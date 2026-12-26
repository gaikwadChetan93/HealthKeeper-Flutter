// Shows an uploaded lab report (PDF) inside the app with pdf.js, in a WebView with no network.
// The app sends the file in base64 chunks; it stays in this page's memory and is never saved.
// pdf.js runs its "worker" on this page (globalThis.pdfjsWorker): a worker script can't be
// loaded from a file:// page.

import * as pdfjsWorker from 'pdfjs-dist/legacy/build/pdf.worker.mjs'
import { getDocument } from 'pdfjs-dist/legacy/build/pdf.mjs'

globalThis.pdfjsWorker = pdfjsWorker

let incoming = null

function post(msg) {
  try {
    window.ReportBridge?.postMessage(JSON.stringify(msg))
  } catch {
    // The app has gone.
  }
}

async function render(bytes) {
  const pages = document.getElementById('pages')
  pages.replaceChildren()
  const task = getDocument({
    data: bytes,
    isEvalSupported: false,
    useSystemFonts: true,
    disableFontFace: false,
    stopAtErrors: false,
  })
  const doc = await task.promise
  const width = pages.clientWidth || window.innerWidth
  const ratio = Math.min(window.devicePixelRatio || 1, 2) * 1.5 // sharp when zoomed in a little
  for (let n = 1; n <= doc.numPages; n++) {
    const page = await doc.getPage(n)
    const base = page.getViewport({ scale: 1 })
    const viewport = page.getViewport({ scale: (width / base.width) * ratio })
    const canvas = document.createElement('canvas')
    canvas.width = Math.floor(viewport.width)
    canvas.height = Math.floor(viewport.height)
    canvas.setAttribute('aria-label', `Page ${n} of ${doc.numPages}`)
    pages.appendChild(canvas)
    await page.render({ canvas, canvasContext: canvas.getContext('2d'), viewport }).promise
    page.cleanup()
  }
  post({ type: 'rendered', pages: doc.numPages })
  // The pages are drawn; let pdf.js free the parsed file.
  await task.destroy().catch(() => {})
}

window.HKR = {
  begin(byteLength) {
    incoming = { bytes: new Uint8Array(byteLength), offset: 0 }
  },
  append(b64) {
    const bin = atob(b64)
    let o = incoming.offset
    for (let i = 0; i < bin.length; i++) incoming.bytes[o++] = bin.charCodeAt(i)
    incoming.offset = o
  },
  end() {
    const { bytes } = incoming
    incoming = null
    render(bytes).catch((e) => post({ type: 'error', code: e?.name === 'PasswordException' ? 'password' : 'unreadable' }))
  },
  clear() {
    document.getElementById('pages').replaceChildren()
  },
}
