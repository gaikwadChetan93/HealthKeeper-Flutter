# Anatomy assets for Body Insights

Builds what `assets/anatomy/` ships: the two 3D bodies, their manifest, and the WebView viewer.
Developer machines only (Node 20+). Nothing in this folder is part of the app, and the built
files are committed, so you only need this to change the models or the viewer.

```bash
cd tool/anatomy
npm ci
npm run build      # fetch.mjs + build_models.mjs + build_viewer.mjs
npm test           # viewer logic tests (node --test)
```

| Step | What it does |
| --- | --- |
| `fetch.mjs` | Downloads the pinned upstream files in `sources.json` into `.cache/` and checks each sha256. |
| `build_models.mjs` | Adds the thyroid (`thyroid.mjs`), simplifies the heavy systems, re-compresses, writes `body-{male,female}.glb` and `manifest.json`. |
| `build_viewer.mjs` | Bundles `viewer/main.mjs` (three.js + our code) into one classic script, `viewer.bundle.js`, and copies `viewer/index.html` to `viewer.html`. |

## Where the models come from

[open-anatomy-3d](https://github.com/MervinR07/open-anatomy-3d) at commit `c050aa7`: code MIT,
models CC BY 4.0 (adapted from BodyParts3D, CC BY 4.0; HuBMAP Human Reference Atlas, CC BY 4.0;
MakeHuman, CC0). The required credit and the list of our changes are in
`assets/anatomy/LICENSES.md`, which the app shows under Settings › About › Licences and on the
Body Insights screen. Keep both up to date when the models change.

Neither BodyParts3D 4.0 nor the HuBMAP reference organs include a thyroid gland, so
`thyroid.mjs` makes one: two lobes and an isthmus, sized from textbook dimensions and placed
against each body's trachea. It is a simplified shape, not a scan.

## Structure keys

Mesh names are open-anatomy-3d's catalog keys (`liver`, `kidney_l`, …) plus `thyroid`. The app
maps its body areas to these keys in `lib/core/body/anatomy_areas.dart`; a test checks that every
key it uses exists in `manifest.json` for both bodies. Renaming a key upstream is a breaking change.

## The viewer

`viewer/main.mjs` runs in a WebView with no network (`connect-src 'none'`). The app sends the
model in base64 chunks and drives it through `window.HK`; the viewer answers on the `BodyBridge`
channel with the messages listed in `viewer/logic.mjs` (`OUTGOING`): anatomy keys and viewer
events only, never results, names or dates. It draws only when something moves.
