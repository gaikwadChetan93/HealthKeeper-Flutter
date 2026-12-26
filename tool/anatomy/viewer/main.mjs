// Body Insights 3D viewer. Runs in a WebView with no network: the app loads viewer.html from
// its own assets and sends the model in base64 chunks. The app drives it through window.HK;
// the viewer answers through the BodyBridge channel with the few messages in logic.mjs.
//
// It only ever learns area ids (liver, kidneys, …), how to draw them, and layer settings.

import {
  Color, HemisphereLight, DirectionalLight, NeutralToneMapping, PerspectiveCamera, Raycaster, Scene,
  SRGBColorSpace, Vector2, Vector3, WebGLRenderer, MeshStandardMaterial, FrontSide, DoubleSide,
} from 'three'
import { GLTFLoader } from 'three/addons/loaders/GLTFLoader.js'
import { OrbitControls } from 'three/addons/controls/OrbitControls.js'
import { MeshoptDecoder } from 'three/addons/libs/meshopt_decoder.module.js'
import { checkOutgoing, ease, frame, isTap, isVisible, mergeSpheres, mix, styleFor, VIEWS } from './logic.mjs'

const FOV = 30
const XRAY_OPACITY = 0.13
const FADED_OPACITY = 0.22
const TWEEN_MS = 650

const state = {
  manifest: null, // structures of the loaded body, by key
  sex: null,
  areaMeshes: {}, // area id -> [structure keys]
  keyToArea: new Map(),
  areaViews: {}, // area id -> 'front' | 'back' | ...
  highlights: {}, // area id -> state
  layers: { systems: ['skin', 'organs'], organCategories: null, extraKeys: [] },
  xray: true,
  focusArea: null,
  focusKey: null,
  paused: false,
  ready: false,
  frames: 0,
  incoming: null, // { bytes, offset }
}

const meshes = new Map() // key -> Mesh
const looks = new Map() // key -> { from, to, start } style tweens
let renderer, scene, camera, controls, bodySphere, homeSphere
let cameraTween = null
let frameRequested = false

// ─── Messages to the app ────────────────────────────────────────

function post(msg) {
  checkOutgoing(msg)
  try {
    window.BodyBridge?.postMessage(JSON.stringify(msg))
  } catch {
    // The app has gone; nothing to tell.
  }
}

// ─── Set-up ─────────────────────────────────────────────────────

function init() {
  const canvas = document.getElementById('body')
  try {
    renderer = new WebGLRenderer({ canvas, antialias: true, alpha: true, powerPreference: 'default' })
  } catch {
    post({ type: 'unsupported', reason: 'webgl' })
    return false
  }
  if (!renderer.getContext()) {
    post({ type: 'unsupported', reason: 'webgl' })
    return false
  }
  renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 2))
  renderer.outputColorSpace = SRGBColorSpace
  renderer.toneMapping = NeutralToneMapping
  renderer.toneMappingExposure = 1.05
  renderer.setClearColor(0x000000, 0)

  scene = new Scene()
  camera = new PerspectiveCamera(FOV, 1, 0.01, 20)
  scene.add(new HemisphereLight(0xffffff, 0xb8c4cc, 1.25))
  const key = new DirectionalLight(0xffffff, 1.7)
  key.position.set(1.2, 2.4, 2.2)
  const fill = new DirectionalLight(0xe8f2ff, 0.55)
  fill.position.set(-2, 1.2, 1)
  const back = new DirectionalLight(0xffffff, 0.7)
  back.position.set(0, 1.6, -2.5)
  scene.add(key, fill, back)

  controls = new OrbitControls(camera, canvas)
  controls.enableDamping = true
  controls.dampingFactor = 0.12
  controls.rotateSpeed = 0.8
  controls.zoomSpeed = 0.9
  controls.panSpeed = 0.8
  controls.screenSpacePanning = true
  controls.minPolarAngle = Math.PI * 0.12
  controls.maxPolarAngle = Math.PI * 0.88
  controls.addEventListener('change', requestRender)
  controls.addEventListener('start', () => { cameraTween = null })

  canvas.addEventListener('webglcontextlost', (e) => {
    e.preventDefault()
    post({ type: 'contextLost' })
  })
  canvas.addEventListener('webglcontextrestored', () => {
    post({ type: 'contextRestored' })
    requestRender()
  })
  listenForTaps(canvas)
  new ResizeObserver(resize).observe(canvas)
  resize()
  return true
}

function resize() {
  if (!renderer) return
  const canvas = renderer.domElement
  const w = canvas.clientWidth, h = canvas.clientHeight
  if (!w || !h) return
  renderer.setSize(w, h, false)
  camera.aspect = w / h
  camera.updateProjectionMatrix()
  requestRender()
}

// ─── Loading a body ─────────────────────────────────────────────

function beginModel(sex, byteLength, manifestJson) {
  state.sex = sex
  state.manifest = new Map(JSON.parse(manifestJson).map((s) => [s.key, s]))
  state.incoming = { bytes: new Uint8Array(byteLength), offset: 0 }
}

function appendChunk(b64) {
  const bin = atob(b64)
  const { bytes } = state.incoming
  let o = state.incoming.offset
  for (let i = 0; i < bin.length; i++) bytes[o++] = bin.charCodeAt(i)
  state.incoming.offset = o
}

function endModel() {
  const { bytes } = state.incoming
  state.incoming = null
  const loader = new GLTFLoader()
  loader.setMeshoptDecoder(MeshoptDecoder)
  loader.parse(bytes.buffer, '', (gltf) => {
    clearBody()
    scene.add(gltf.scene)
    gltf.scene.traverse((o) => {
      if (!o.isMesh) return
      // GLTFLoader makes names unique: the skin mesh inside the "skin" group becomes "skin_1".
      const key = state.manifest.has(o.name) ? o.name : o.name.replace(/_\d+$/, '')
      const info = state.manifest.get(key)
      if (!info) {
        o.visible = false
        return
      }
      o.material = materialFor(info)
      o.userData.key = key
      meshes.set(key, o)
    })
    const all = [...state.manifest.values()]
    bodySphere = mergeSpheres(all.filter((s) => s.system === 'skin'))
    // Home framing: head to pelvis, where the organs are. Pinch out for the whole body.
    homeSphere = mergeSpheres(all.filter((s) => s.system === 'organs')) ?? bodySphere
    applyLayers()
    applyHighlights(true)
    setView('front', true)
    state.ready = true
    requestRender()
    post({ type: 'ready', sex: state.sex, triangles: countTriangles() })
  }, () => post({ type: 'error', code: 'model' }))
}

function clearBody() {
  for (const m of meshes.values()) {
    m.geometry.dispose()
    m.material.dispose()
    m.removeFromParent()
  }
  meshes.clear()
  looks.clear()
  for (const c of [...scene.children]) if (!c.isLight) scene.remove(c)
}

function countTriangles() {
  let n = 0
  for (const m of meshes.values()) n += (m.geometry.index?.count ?? m.geometry.attributes.position.count) / 3
  return Math.round(n)
}

// ─── Materials ──────────────────────────────────────────────────

function materialFor(info) {
  const skin = info.system === 'skin'
  const base = new Color(skin ? '#dfe6ea' : info.color)
  const mat = new MeshStandardMaterial({
    color: base.clone(),
    roughness: skin ? 0.35 : info.system === 'skeleton' ? 0.75 : 0.55,
    metalness: 0,
    side: skin ? FrontSide : DoubleSide,
  })
  mat.userData = {
    base,
    skin,
    rimColor: { value: new Color(skin ? '#8fb8c0' : '#000000') },
    rimStrength: { value: skin ? 0.55 : 0 },
    style: styleFor('none'),
  }
  mat.onBeforeCompile = (shader) => {
    shader.uniforms.uRimColor = mat.userData.rimColor
    shader.uniforms.uRimStrength = mat.userData.rimStrength
    shader.fragmentShader = shader.fragmentShader
      .replace('#include <common>', '#include <common>\nuniform vec3 uRimColor;\nuniform float uRimStrength;')
      // Skin gets a light additive glow. Organs blend their edge towards the state colour
      // instead: adding a colour to a pale organ (thyroid, pancreas) hardly shows.
      .replace('#include <opaque_fragment>', skin
        ? `#include <opaque_fragment>
        float hkRim = pow(1.0 - saturate(abs(dot(normal, normalize(vViewPosition)))), 2.2);
        gl_FragColor.rgb += uRimColor * hkRim * uRimStrength;
        gl_FragColor.a = max(gl_FragColor.a, min(1.0, gl_FragColor.a + hkRim * uRimStrength * 0.6));`
        : `#include <opaque_fragment>
        float hkRim = pow(1.0 - saturate(abs(dot(normal, normalize(vViewPosition)))), 1.6);
        gl_FragColor.rgb = mix(gl_FragColor.rgb, uRimColor, saturate(hkRim * uRimStrength));`)
  }
  return mat
}

/** Draws one structure with a style (fading from its current look). */
function setLook(key, to, instant) {
  const mesh = meshes.get(key)
  if (!mesh || mesh.material.userData.skin) return
  const from = mesh.material.userData.style
  if (instant) {
    paint(mesh, to)
    looks.delete(key)
  } else {
    looks.set(key, { from, to, start: performance.now() })
  }
}

function paint(mesh, s) {
  const mat = mesh.material
  const base = mat.userData.base
  const c = s.tint ? mix([base.r, base.g, base.b], linear(s.tint), s.tintAmount) : [base.r, base.g, base.b]
  mat.color.setRGB(c[0], c[1], c[2])
  const e = linear(s.emissive)
  mat.emissive.setRGB(e[0] * s.emissiveAmount, e[1] * s.emissiveAmount, e[2] * s.emissiveAmount)
  const r = linear(s.rim)
  mat.userData.rimColor.value.setRGB(r[0], r[1], r[2])
  mat.userData.rimStrength.value = s.rimStrength
  mat.userData.style = s
}

function lerpStyle(a, b, t) {
  const tint = b.tint ?? a.tint
  return {
    tint,
    tintAmount: (a.tint ? a.tintAmount : 0) + ((b.tint ? b.tintAmount : 0) - (a.tint ? a.tintAmount : 0)) * t,
    emissive: mix(a.emissive, b.emissive, t),
    emissiveAmount: a.emissiveAmount + (b.emissiveAmount - a.emissiveAmount) * t,
    rim: mix(a.rim, b.rim, t),
    rimStrength: a.rimStrength + (b.rimStrength - a.rimStrength) * t,
  }
}

function stepLooks(now) {
  for (const [key, l] of looks) {
    const t = ease((now - l.start) / 350)
    paint(meshes.get(key), lerpStyle(l.from, l.to, t))
    if (t >= 1) looks.delete(key)
  }
  return looks.size > 0
}

function linear(rgb) {
  const c = new Color().setRGB(rgb[0], rgb[1], rgb[2], SRGBColorSpace)
  return [c.r, c.g, c.b]
}

// ─── Layers, X-ray, highlights, focus ───────────────────────────

function applyLayers() {
  for (const [key, mesh] of meshes) {
    const info = state.manifest.get(key)
    const inFocus = !state.focusArea && !state.focusKey ? true : focusKeys().includes(key)
    mesh.visible = isVisible(info, state.layers) || (inFocus && (state.focusArea || state.focusKey) !== null)
    const mat = mesh.material
    if (mat.userData.skin) {
      mat.transparent = state.xray
      mat.opacity = state.xray ? XRAY_OPACITY : 1
      mat.depthWrite = !state.xray
      mat.color.copy(state.xray ? new Color('#dfe6ea') : new Color('#e3b59a'))
      mat.userData.rimStrength.value = state.xray ? 0.55 : 0.12
      mesh.renderOrder = 10
    } else {
      const faded = (state.focusArea || state.focusKey) && !inFocus
      mat.transparent = Boolean(faded)
      mat.opacity = faded ? FADED_OPACITY : 1
      mat.depthWrite = !faded
      mesh.renderOrder = faded ? 5 : 0
    }
    mat.needsUpdate = true
  }
  requestRender()
}

function focusKeys() {
  if (state.focusArea) return state.areaMeshes[state.focusArea] ?? []
  if (state.focusKey) return [state.focusKey]
  return []
}

function applyHighlights(instant = false) {
  const selected = new Set(focusKeys())
  for (const key of meshes.keys()) {
    const area = state.keyToArea.get(key)
    const look = area ? state.highlights[area] ?? 'none' : 'none'
    setLook(key, styleFor(look, selected.has(key)), instant)
  }
  requestRender()
}

function focus(area, key) {
  state.focusArea = area ?? null
  state.focusKey = area ? null : key ?? null
  applyLayers()
  applyHighlights()
  const keys = focusKeys()
  if (!keys.length) return
  const sphere = mergeSpheres(keys.map((k) => state.manifest.get(k)).filter(Boolean))
  const view = (area && state.areaViews[area]) || nearestView()
  const f = frame(sphere.center, Math.max(sphere.radius, 0.06), VIEWS[view], FOV, camera.aspect, 1.6)
  moveCamera(f)
}

function nearestView() {
  const d = new Vector3().subVectors(camera.position, controls.target).normalize()
  let best = 'front', bestDot = -2
  for (const [name, v] of Object.entries(VIEWS)) {
    const dot = d.x * v[0] + d.y * v[1] + d.z * v[2]
    if (dot > bestDot) { best = name; bestDot = dot }
  }
  return best
}

function setView(name, instant = false) {
  if (!homeSphere) return
  const dir = VIEWS[name] ?? VIEWS.front
  const f = frame(homeSphere.center, homeSphere.radius, dir, FOV, camera.aspect, 0.98)
  const whole = frame(bodySphere.center, bodySphere.radius, dir, FOV, camera.aspect, 1.05)
  controls.minDistance = 0.12
  controls.maxDistance = whole.distance * 1.15
  moveCamera(f, instant)
}

function moveCamera(f, instant = false) {
  if (instant) {
    camera.position.fromArray(f.position)
    controls.target.fromArray(f.target)
    controls.update()
    requestRender()
    return
  }
  cameraTween = {
    fromPos: camera.position.clone(), toPos: new Vector3().fromArray(f.position),
    fromTarget: controls.target.clone(), toTarget: new Vector3().fromArray(f.target),
    start: performance.now(),
  }
  requestRender()
}

function stepCamera(now) {
  if (!cameraTween) return false
  const t = ease((now - cameraTween.start) / TWEEN_MS)
  camera.position.lerpVectors(cameraTween.fromPos, cameraTween.toPos, t)
  controls.target.lerpVectors(cameraTween.fromTarget, cameraTween.toTarget, t)
  if (t >= 1) cameraTween = null
  return cameraTween !== null
}

// ─── Taps ───────────────────────────────────────────────────────

function listenForTaps(canvas) {
  let down = null
  let pointers = 0
  canvas.addEventListener('pointerdown', (e) => {
    pointers++
    down = pointers === 1 ? { x: e.clientX, y: e.clientY, t: performance.now() } : null
  })
  const end = (e) => {
    pointers = Math.max(0, pointers - 1)
    if (e.type === 'pointerup' && isTap(down, { x: e.clientX, y: e.clientY, t: performance.now() })) pick(e)
    down = null
  }
  canvas.addEventListener('pointerup', end)
  canvas.addEventListener('pointercancel', end)
}

const raycaster = new Raycaster()
function pick(e) {
  if (!state.ready) return
  const rect = renderer.domElement.getBoundingClientRect()
  const p = new Vector2(((e.clientX - rect.left) / rect.width) * 2 - 1, -((e.clientY - rect.top) / rect.height) * 2 + 1)
  raycaster.setFromCamera(p, camera)
  const targets = [...meshes.values()].filter((m) => m.visible && !(m.material.userData.skin && state.xray)
    && !(m.material.transparent && m.material.opacity < 0.5))
  const hit = raycaster.intersectObjects(targets, false)[0]
  if (!hit) {
    post({ type: 'cleared' })
    return
  }
  const key = hit.object.userData.key
  post({ type: 'selected', area: state.keyToArea.get(key) ?? null, key })
}

// ─── Drawing on demand ──────────────────────────────────────────

function requestRender() {
  if (frameRequested || state.paused || !renderer) return
  frameRequested = true
  requestAnimationFrame(drawFrame)
}

function drawFrame(now) {
  frameRequested = false
  if (state.paused) return
  const tweening = stepCamera(now)
  const fading = stepLooks(now)
  const moving = controls.update()
  renderer.render(scene, camera)
  state.frames++
  if (tweening || fading || moving) requestRender()
}

// ─── The app's API ──────────────────────────────────────────────

window.HK = {
  /** Area ids, their structures in this body, and the side each is best seen from. */
  setAreas(json) {
    const { areas, views } = JSON.parse(json)
    state.areaMeshes = areas
    state.areaViews = views ?? {}
    state.keyToArea = new Map()
    for (const [area, keys] of Object.entries(areas)) for (const k of keys) state.keyToArea.set(k, area)
    applyHighlights(true)
  },
  beginModel,
  appendChunk,
  endModel,
  setLayers(json) {
    state.layers = JSON.parse(json)
    applyLayers()
  },
  setXray(on) {
    state.xray = Boolean(on)
    applyLayers()
  },
  setHighlights(json) {
    state.highlights = JSON.parse(json)
    applyHighlights()
  },
  focus(area, key) {
    focus(area || null, key || null)
  },
  clearFocus() {
    state.focusArea = null
    state.focusKey = null
    applyLayers()
    applyHighlights()
  },
  setView(name) {
    setView(name)
  },
  reset() {
    state.focusArea = null
    state.focusKey = null
    applyLayers()
    applyHighlights()
    setView('front')
  },
  zoom(factor) {
    const d = new Vector3().subVectors(camera.position, controls.target)
    const len = Math.min(controls.maxDistance, Math.max(controls.minDistance, d.length() / factor))
    moveCamera({ position: controls.target.clone().add(d.setLength(len)).toArray(), target: controls.target.toArray() })
  },
  pause() {
    state.paused = true
  },
  resume() {
    state.paused = false
    requestRender()
  },
  dispose() {
    clearBody()
    renderer?.dispose()
    renderer?.forceContextLoss()
    renderer = null
  },
  /** For tests: what is on screen now. Anatomy and camera only. */
  debugState() {
    return JSON.stringify({
      ready: state.ready, sex: state.sex, frames: state.frames, xray: state.xray, paused: state.paused,
      layers: state.layers, focusArea: state.focusArea, focusKey: state.focusKey,
      visible: [...meshes.values()].filter((m) => m.visible).length,
      highlights: state.highlights,
      camera: {
        position: camera.position.toArray().map((v) => +v.toFixed(3)),
        target: controls.target.toArray().map((v) => +v.toFixed(3)),
        distance: +camera.position.distanceTo(controls.target).toFixed(3),
      },
      looks: Object.fromEntries([...meshes].filter(([, m]) => m.material.userData.style.rimStrength > 0)
        .map(([k, m]) => [k, +m.material.userData.style.rimStrength.toFixed(2)])),
    })
  },
}

init()
