import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import { test } from 'node:test'
import {
  AREA_STATES, checkOutgoing, ease, frame, isTap, isVisible, mergeSpheres, OUTGOING, styleFor, VIEWS,
} from './logic.mjs'

test('each area state has its own look, and none of them is red', () => {
  const looks = AREA_STATES.map((s) => JSON.stringify(styleFor(s)))
  assert.equal(new Set(looks).size, AREA_STATES.length)
  for (const s of AREA_STATES) {
    const { tint, rim } = styleFor(s)
    for (const c of [tint, rim].filter(Boolean)) {
      const redOnly = c[0] > 0.8 && c[1] < 0.35 && c[2] < 0.35
      assert.equal(redOnly, false, `${s} uses red`)
    }
  }
})

test('no data looks like plain anatomy; attention stands out more than info', () => {
  const none = styleFor('none')
  assert.equal(none.tint, null)
  assert.equal(none.rimStrength, 0)
  assert.equal(none.emissiveAmount, 0)
  assert.ok(styleFor('attention').tintAmount > styleFor('info').tintAmount)
  assert.ok(styleFor('attention').rimStrength > styleFor('info').rimStrength)
  // Related and earlier findings only get an edge, never a fill.
  assert.equal(styleFor('related').tint, null)
  assert.equal(styleFor('history').tint, null)
})

test('selection adds an edge on top of the state', () => {
  for (const s of AREA_STATES) {
    assert.ok(styleFor(s, true).rimStrength > styleFor(s).rimStrength, s)
    assert.deepEqual(styleFor(s, true).tint, styleFor(s).tint, s)
  }
})

test('layers: systems, organ groups and extra structures', () => {
  const liver = { key: 'liver', system: 'organs', category: 'Digestive' }
  const lung = { key: 'lung_l', system: 'organs', category: 'Respiratory' }
  const aorta = { key: 'aorta', system: 'vessels', category: 'Cardiovascular' }
  const femur = { key: 'femur_l', system: 'skeleton', category: 'Musculoskeletal' }
  const organs = { systems: ['skin', 'organs'], organCategories: null, extraKeys: ['aorta'] }
  assert.ok(isVisible(liver, organs))
  assert.ok(isVisible(aorta, organs)) // shown with the organs although vessels are off
  assert.equal(isVisible(femur, organs), false)
  const digestive = { systems: ['organs'], organCategories: ['Digestive'] }
  assert.ok(isVisible(liver, digestive))
  assert.equal(isVisible(lung, digestive), false)
  assert.ok(isVisible(femur, { systems: ['skeleton'], organCategories: ['Digestive'] }))
})

test('framing keeps the whole sphere in view, from the chosen side', () => {
  const f = frame([0, 1, 0], 0.5, VIEWS.back, 30, 0.6)
  assert.deepEqual(f.target, [0, 1, 0])
  assert.ok(f.position[2] < 0, 'back view looks from behind')
  // The sphere fits the narrower (horizontal) field of view.
  const hFov = 2 * Math.atan(Math.tan((15 * Math.PI) / 180) * 0.6)
  assert.ok(f.distance * Math.sin(hFov / 2) >= 0.5)
  assert.ok(VIEWS.left[0] > 0, "the person's left is +X")
})

test('merged spheres contain every part', () => {
  const parts = [{ center: [-0.06, 1.1, 0], radius: 0.05 }, { center: [0.06, 1.1, 0], radius: 0.05 }]
  const m = mergeSpheres(parts)
  for (const p of parts) {
    const d = Math.hypot(...p.center.map((c, i) => c - m.center[i]))
    assert.ok(d + p.radius <= m.radius + 1e-9)
  }
  assert.equal(mergeSpheres([]), null)
})

test('a tap is short and still; a drag is not', () => {
  const down = { x: 100, y: 100, t: 0 }
  assert.ok(isTap(down, { x: 104, y: 103, t: 120 }))
  assert.equal(isTap(down, { x: 140, y: 100, t: 120 }), false) // rotated
  assert.equal(isTap(down, { x: 100, y: 100, t: 900 }), false) // long press
  assert.equal(isTap(null, { x: 100, y: 100, t: 10 }), false) // second finger
})

test('only the listed messages and fields may be sent to the app', () => {
  assert.doesNotThrow(() => checkOutgoing({ type: 'selected', area: 'liver', key: 'liver' }))
  assert.doesNotThrow(() => checkOutgoing({ type: 'ready', sex: 'female', triangles: 1 }))
  assert.throws(() => checkOutgoing({ type: 'selected', area: 'liver', key: 'liver', value: 68 }))
  assert.throws(() => checkOutgoing({ type: 'log', text: 'anything' }))
  assert.throws(() => checkOutgoing({ type: 'error', code: { nested: true } }))
  for (const fields of Object.values(OUTGOING)) assert.ok(fields.includes('type'))
})

test('easing starts and ends in place', () => {
  assert.equal(ease(0), 0)
  assert.equal(ease(1), 1)
  assert.equal(ease(2), 1)
  assert.ok(ease(0.25) < 0.25 && ease(0.75) > 0.75)
})

test('the built viewer and models are in assets/anatomy, with a thyroid in both bodies', () => {
  const manifest = JSON.parse(readFileSync(new URL('../../../assets/anatomy/manifest.json', import.meta.url)))
  for (const sex of ['male', 'female']) {
    const keys = manifest.models[sex].structures.map((s) => s.key)
    for (const k of ['thyroid', 'liver', 'kidney_l', 'kidney_r', 'heart', 'pancreas', 'skin']) {
      assert.ok(keys.includes(k), `${sex} lacks ${k}`)
    }
    assert.ok(manifest.models[sex].bytes < 5_000_000, `${sex} model is too large for the app`)
  }
  assert.ok(manifest.models.male.structures.some((s) => s.key === 'prostate'))
  assert.ok(manifest.models.female.structures.some((s) => s.key === 'ovary_l'))
})
