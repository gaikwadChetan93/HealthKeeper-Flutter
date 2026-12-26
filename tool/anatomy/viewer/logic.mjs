// The parts of the Body Insights viewer that don't need WebGL: how each area state looks,
// which structures a layer setting shows, camera placement, taps, and what may be sent to
// the app. Tested with `node --test` (logic.test.mjs).

/** The looks the app can ask for. No red: there is no medically validated severity scale. */
export const AREA_STATES = ['none', 'info', 'attention', 'related', 'history']

const BLUE = [0.31, 0.56, 0.85]
const AMBER = [0.95, 0.64, 0.23]
const SLATE = [0.49, 0.55, 0.65]
const TEAL = [0.06, 0.46, 0.43] // AppColors.primary, #0F766E

/**
 * How a structure is drawn for an area state, and whether it is selected.
 * tint: mixed into the base colour; emissive: a soft self-glow; rim: a fresnel edge glow.
 */
export function styleFor(state, selected = false) {
  const s = { tint: null, tintAmount: 0, emissive: [0, 0, 0], emissiveAmount: 0, rim: [0, 0, 0], rimStrength: 0 }
  switch (state) {
    case 'info':
      Object.assign(s, { tint: BLUE, tintAmount: 0.2, emissive: BLUE, emissiveAmount: 0.05, rim: BLUE, rimStrength: 0.45 })
      break
    case 'attention':
      Object.assign(s, { tint: AMBER, tintAmount: 0.5, emissive: AMBER, emissiveAmount: 0.22, rim: AMBER, rimStrength: 0.9 })
      break
    case 'related':
      Object.assign(s, { rim: AMBER, rimStrength: 0.75 })
      break
    case 'history':
      Object.assign(s, { rim: SLATE, rimStrength: 0.7 })
      break
    default:
      break
  }
  if (selected) {
    // A selected area keeps its state colour and gains a teal edge, so both stay readable.
    s.rim = state === 'none' || state === undefined ? TEAL : mix(s.rim, TEAL, 0.35)
    s.rimStrength = Math.max(s.rimStrength, 0.9) + 0.3
    s.emissiveAmount += 0.04
  }
  return s
}

export const SYSTEMS = ['skin', 'skeleton', 'muscles', 'organs', 'vessels', 'nerves']

/**
 * Whether a structure is shown for a layer setting:
 * { systems: [...], organCategories: [...] | null (all), extraKeys: [...] }.
 * extraKeys show structures of a hidden system (the heart's main vessels with the organs).
 */
export function isVisible(structure, layers) {
  if ((layers.extraKeys ?? []).includes(structure.key)) return true
  if (!layers.systems.includes(structure.system)) return false
  if (structure.system === 'organs' && Array.isArray(layers.organCategories)) {
    return layers.organCategories.includes(structure.category)
  }
  return true
}

/** Camera directions, as seen from the person's front. Their left side is +X. */
export const VIEWS = {
  front: [0, 0, 1],
  back: [0, 0, -1],
  left: [1, 0, 0],
  right: [-1, 0, 0],
}

/** Camera position and target that frame a sphere from a direction. */
export function frame(center, radius, direction, fovDeg, aspect, margin = 1.15) {
  const vFov = (fovDeg * Math.PI) / 180
  const hFov = 2 * Math.atan(Math.tan(vFov / 2) * aspect)
  const fit = Math.min(vFov, hFov)
  const distance = (radius * margin) / Math.sin(fit / 2)
  const d = normalize(direction)
  return { target: [...center], position: center.map((c, i) => c + d[i] * distance), distance }
}

/** The smallest simple sphere around several spheres (good enough to frame them). */
export function mergeSpheres(spheres) {
  if (spheres.length === 0) return null
  const min = [Infinity, Infinity, Infinity]
  const max = [-Infinity, -Infinity, -Infinity]
  for (const { center, radius } of spheres) {
    for (let i = 0; i < 3; i++) {
      min[i] = Math.min(min[i], center[i] - radius)
      max[i] = Math.max(max[i], center[i] + radius)
    }
  }
  const center = min.map((v, i) => (v + max[i]) / 2)
  let radius = 0
  for (const s of spheres) radius = Math.max(radius, dist(center, s.center) + s.radius)
  return { center, radius }
}

/** A tap is a short press that barely moved; anything else is a drag (rotate, pan or zoom). */
export function isTap(down, up, { maxMove = 10, maxMs = 450 } = {}) {
  if (!down || !up) return false
  return Math.hypot(up.x - down.x, up.y - down.y) <= maxMove && up.t - down.t <= maxMs
}

/**
 * The only messages the viewer sends to the app, with their only allowed fields. They name
 * anatomy and viewer events, never results, names or dates.
 */
export const OUTGOING = {
  ready: ['type', 'sex', 'triangles'],
  selected: ['type', 'area', 'key'],
  cleared: ['type'],
  unsupported: ['type', 'reason'],
  contextLost: ['type'],
  contextRestored: ['type'],
  error: ['type', 'code'],
}

export function checkOutgoing(msg) {
  const allowed = OUTGOING[msg?.type]
  if (!allowed) throw new Error(`unknown message ${msg?.type}`)
  for (const k of Object.keys(msg)) {
    if (!allowed.includes(k)) throw new Error(`field ${k} not allowed in ${msg.type}`)
    const v = msg[k]
    if (v !== null && typeof v === 'object') throw new Error(`field ${k} must be a plain value`)
  }
  return msg
}

/** Eases a 0..1 progress (smooth start and end). */
export function ease(t) {
  const x = Math.min(1, Math.max(0, t))
  return x < 0.5 ? 4 * x * x * x : 1 - Math.pow(-2 * x + 2, 3) / 2
}

export function mix(a, b, t) {
  return a.map((v, i) => v + (b[i] - v) * t)
}

function normalize(v) {
  const l = Math.hypot(...v) || 1
  return v.map((x) => x / l)
}

function dist(a, b) {
  return Math.hypot(a[0] - b[0], a[1] - b[1], a[2] - b[2])
}
