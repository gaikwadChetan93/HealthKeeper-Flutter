// A thyroid gland for the anatomy models, which have none: BodyParts3D 4.0 and the HuBMAP
// reference organs don't include one. This is Health Keeper's own simplified shape (not a scan):
// two pear-shaped lobes beside the trachea joined by an isthmus in front of it, sized from
// textbook dimensions (each lobe about 5 x 2 x 2 cm; isthmus about 2 cm wide, 1.5 cm tall)
// and placed against the model's own trachea, so it fits both bodies.

/** Bounds of the trachea in model space (metres, Y up, front = +Z). */
export function thyroidMesh(trachea, { scale = 1 } = {}) {
  const halfWidth = (trachea.max[0] - trachea.min[0]) / 2
  const cx = (trachea.max[0] + trachea.min[0]) / 2
  const cz = (trachea.max[2] + trachea.min[2]) / 2
  const front = trachea.max[2]
  const top = trachea.max[1] // the cricoid: the lobes rise a little above it

  const parts = []
  const s = scale
  for (const side of [-1, 1]) {
    const rx = 0.0095 * s, ry = 0.024 * s, rz = 0.0085 * s
    parts.push(ellipsoid({
      center: [cx + side * (halfWidth + rx * 0.45), top - 0.017 * s, cz + 0.0055 * s],
      radii: [rx, ry, rz],
      // Pear-shaped: full at the lower third, tapering to a narrow upper pole that leans
      // in towards the midline.
      shape: (t) => {
        const taper = t > 0 ? 1 - 0.45 * Math.pow(t, 1.6) : 1 - 0.15 * Math.pow(-t, 2.2)
        return { scale: taper, dx: -side * 0.0035 * s * Math.max(0, t) }
      },
    }))
  }
  // Isthmus: a thin band in front of the 2nd-4th tracheal rings, bowed around the trachea
  // and running into the lower part of both lobes.
  parts.push(ellipsoid({
    center: [cx, top - 0.025 * s, front - 0.0012 * s],
    radii: [halfWidth + 0.0105 * s, 0.0058 * s, 0.0026 * s],
    bow: 14,
  }))
  return merge(parts)
}

function ellipsoid({ center, radii, shape = () => ({ scale: 1, dx: 0 }), bow = 0, rings = 24, segments = 36 }) {
  const pos = []
  const idx = []
  for (let i = 0; i <= rings; i++) {
    const v = i / rings
    const phi = v * Math.PI
    const t = Math.cos(phi) // +1 at the top, -1 at the bottom
    const r = Math.sin(phi)
    const { scale, dx } = shape(t)
    for (let j = 0; j <= segments; j++) {
      const theta = (j / segments) * Math.PI * 2
      const x = radii[0] * r * Math.cos(theta) * scale + dx
      const y = radii[1] * t
      let z = radii[2] * r * Math.sin(theta) * scale
      z -= bow * x * x // wraps around the trachea
      pos.push(center[0] + x, center[1] + y, center[2] + z)
    }
  }
  const row = segments + 1
  for (let i = 0; i < rings; i++) {
    for (let j = 0; j < segments; j++) {
      const a = i * row + j, b = a + row
      if (i !== 0) idx.push(a, b, a + 1)
      if (i !== rings - 1) idx.push(a + 1, b, b + 1)
    }
  }
  return { pos, idx }
}

function merge(parts) {
  const pos = [], idx = []
  for (const p of parts) {
    const base = pos.length / 3
    pos.push(...p.pos)
    for (const i of p.idx) idx.push(i + base)
  }
  const position = new Float32Array(pos)
  return { position, normal: normals(position, idx), index: new Uint16Array(idx) }
}

function normals(p, idx) {
  const n = new Float32Array(p.length)
  for (let k = 0; k < idx.length; k += 3) {
    const [a, b, c] = [idx[k] * 3, idx[k + 1] * 3, idx[k + 2] * 3]
    const e1 = [p[b] - p[a], p[b + 1] - p[a + 1], p[b + 2] - p[a + 2]]
    const e2 = [p[c] - p[a], p[c + 1] - p[a + 1], p[c + 2] - p[a + 2]]
    const f = [e1[1] * e2[2] - e1[2] * e2[1], e1[2] * e2[0] - e1[0] * e2[2], e1[0] * e2[1] - e1[1] * e2[0]]
    for (const v of [a, b, c]) for (let d = 0; d < 3; d++) n[v + d] += f[d]
  }
  // Seam vertices of a sphere are duplicated: average them by position so the seam is smooth.
  const byPos = new Map()
  for (let v = 0; v < p.length; v += 3) {
    const key = `${p[v].toFixed(6)},${p[v + 1].toFixed(6)},${p[v + 2].toFixed(6)}`
    if (!byPos.has(key)) byPos.set(key, [])
    byPos.get(key).push(v)
  }
  for (const vs of byPos.values()) {
    if (vs.length < 2) continue
    const sum = [0, 0, 0]
    for (const v of vs) for (let d = 0; d < 3; d++) sum[d] += n[v + d]
    for (const v of vs) for (let d = 0; d < 3; d++) n[v + d] = sum[d]
  }
  for (let v = 0; v < n.length; v += 3) {
    const l = Math.hypot(n[v], n[v + 1], n[v + 2]) || 1
    n[v] /= l; n[v + 1] /= l; n[v + 2] /= l
  }
  return n
}
