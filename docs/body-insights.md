# Body Insights

Body Insights shows a family member's lab results on an interactive 3D body. You can turn it,
zoom in, tap an organ, change layers and use X-ray mode. Each body area lists the results that
relate to it, with the value, the range, the date and the source report, and a way to open the
original file. It also works with no results at all: you can explore the body and read what each
part does.

It is an aid to understanding, not a diagnostic tool. Everything below about wording, colours and
data follows from that.

- Entry points:
  - the home card
  - Health overview › Body Insights
  - Lab results › Show on the body
  - a lab test › Show on the body, which opens that test's area
- Route: `Routes.body(memberId, {area})`, the path `/body/:memberId?area=`
- Code:
  - `lib/core/body/`: pure logic, unit-tested
  - `lib/core/state/body_providers.dart`
  - `lib/features/body/`: screens, widgets and the WebView hosts
  - `tool/anatomy/`: the asset pipeline and the JS viewer source

## How it works

```
API  /v1/lab-catalog            ──►  LabCatalog (tests, body_areas, per-test body links)
API  /v1/members/:id/lab-tests/summary?as_of=  ──►  latest result per test + history
                                       │
                      buildBodyMap(catalog, summaries, sex)       lib/core/body/body_findings.dart
                                       │
                    BodyMap: per area → direct / related findings, AreaState
                                       │
          ┌────────────────────────────┴───────────────────────────┐
   Flutter UI (all text)                                  BodyViewController
   area list, detail panel, timeline,                     setHighlights({areaId: state}),
   general results, disclaimer                            focus(area), layers, X-ray, views
                                                                   │  (area ids + states only)
                                                          WebView: three.js viewer (no network)
```

- **The mapping from tests to body areas lives in the server's lab catalog**
  (`healthkeeper-backend/src/healthkeeper/labs/catalog.json`):
  - `body_areas` lists the areas.
  - Each test has a `body` list of `{area, kind: direct|related, sex?, why}`.
  - The server validates the links at start-up.
  - The mapping is versioned with the catalog, reviewed in git, and the same for every client.
- **The app maps area ids to meshes** in `lib/core/body/anatomy_areas.dart`. This is also where
  the camera side and the plain-language "what it does" text live.
- **What goes to General instead of the body:**
  - an area id the app doesn't know
  - a test linked only to the other body
  - a test with no links (blood count, sugar, electrolytes, custom tests)
  - everything, when an older server sends no links

  General results are grouped by catalog category.
- **Area states** (`AreaState`). There is no red, because we have no validated severity scale,
  only a flag against a range:

  | State | When | Look |
  | --- | --- | --- |
  | `none` | no linked results | natural anatomy |
  | `info` | linked results, none outside range | blue tint |
  | `attention` | a **direct** link's latest result is outside range | amber fill and edge |
  | `related` | only **related** links are outside range | amber edge |
  | `history` | nothing outside now, but an earlier result was | slate edge |

  - A selected area keeps its state colour and gains a teal edge.
  - "Back in range" needs a later in-range result of the **same test**. A test missing from a
    later report never counts as resolved.
- **History.** The summary gives each test:
  - `previous`, with its flag
  - `history: {first_taken_on, flagged_count, last_flagged_on}`

  The timeline re-requests the summary with `as_of`, so the body shows what was known on that
  date.
- **The original file** comes from `GET /v1/lab-reports/{id}/source`. It is shown only when the
  report was uploaded (`source_file`), never for a typed-in report:
  - PDFs render in a second network-free WebView with pdf.js (`ReportViewController`).
  - Photos render with `Image.memory`.
  - The bytes are held in memory only.

## Why a WebView with three.js

| Option | Verdict |
| --- | --- |
| `flutter_scene` | marked experimental, not for production |
| Thermion (Filament for Dart) | 0.3.x, a single maintainer |
| Native SceneView / SceneKit in platform views | two renderers to build and keep in step |
| **three.js r188 in a bundled WebView** | chosen |

three.js gives us:
- mesh-level picking
- per-material highlighting and transparency for X-ray mode
- a mature, MIT-licensed codebase
- the same code on Android and iOS

`BodyViewController` keeps the renderer replaceable: the screen and the tests only see that
interface, and `FakeBodyViewController` drives the widget tests.

**Viewer rules** (`tool/anatomy/viewer/`):
- Loading and network:
  - It loads with `loadFlutterAsset`: no local server, no open port.
  - The CSP has `connect-src 'none'`.
  - A `NavigationDelegate` allows only the asset page (`isAllowedViewerUrl`).
- Data:
  - The model bytes are sent in base64 chunks, encoded in `compute`.
  - Messages from the page are parsed strictly (`parseBodyEvent`): at most 512 characters, known
    keys only, tokens `[a-z0-9_]{1,40}`.
  - Commands to the page quote every value with `jsonEncode`.
- Drawing:
  - It draws only while something moves (render on demand).
  - The pixel ratio is capped at 2. No shadows and no post-processing.
  - It pauses when the app is in the background.
- Fallback: no WebGL, a 20-second load timeout, or a second lost GL context all lead to
  `BodyUnsupported`. The screen then keeps everything except the 3D view, through the area list.

## Privacy: what each part receives

| Component | Receives | Never receives |
| --- | --- | --- |
| API (our own server) | the same lab data as before; reads its own stored file for `/source` | — |
| Body viewer WebView | the static model, structure keys, area ids, area states, layer and camera commands | values, units, test names, dates, member names, report ids |
| Report WebView | the bytes of one original report, in memory, while that screen is open | anything else; it has no network |
| Device storage | nothing new (no cache, no files, no logs) | — |
| Third parties | nothing (no CDN, fonts, analytics or AI service) | — |

- Every provider is keyed by `memberId` and by the signed-in account
  (`authProvider.select((s) => s.me?.id)`).
- The summary provider refuses an answer for a different member.
- Switching member clears the selection.
- The server scopes both new endpoints to the caller.

## Medical safety rules (keep them when changing the feature)

- **Wording:**
  - Say "outside the range on its report" or "outside its range", never "abnormal liver" or any
    diagnosis.
  - A related link's `why` says what the test does **not** measure. For example, lipids are risk
    markers and don't measure the heart.
- **Sources:** every result shows its source report, its date, whether it was read from an upload
  or typed in, and a link to the report (and the original file, if there is one).
- **Missing data is never shown as healthy:**
  - "No linked results yet" is a neutral state, not a green one.
  - Results with no range to compare are counted separately and never make an area attention.
- **No scores:** no per-organ health scores, rankings or percentages.
- **Disclaimer:** shown on the overview and in each area panel, word for word, from
  `bodyDisclaimerText`.

## Changing the mapping (governance)

1. Edit the test's `body` links in the backend's `catalog.json`:
   - Use `direct` only when the test mainly reflects that area. Otherwise use `related`.
   - Write a plain `why`, and add `sex` when the area exists in one body only.
2. Bump the catalog `version`, then run the backend tests. A bad area, kind or sex, or an empty
   `why`, fails at start-up and in `tests/test_labs.py`.
3. **Have a clinician review the change.** The first mapping (49 of the 93 tests) and the organ
   texts still need this before release.
4. Only for a new area:
   - Add it to `AnatomyAreas.all` with its structures, view and `about` text.
   - Add it to the catalog's `body_areas`.
   - Run `flutter test test/body_findings_test.dart`, which checks every structure key against
     `assets/anatomy/manifest.json` for both bodies.

## Assets and licences

- **Bodies:** [open-anatomy-3d](https://github.com/MervinR07/open-anatomy-3d) at `c050aa7`.
  - The models are CC BY 4.0, adapted from BodyParts3D (CC BY 4.0), the HuBMAP Human Reference
    Atlas (CC BY 4.0) and MakeHuman (CC0).
  - Neither BodyParts3D 4.0 nor HuBMAP has a thyroid, so `tool/anatomy/thyroid.mjs` builds a
    simplified one (two lobes and an isthmus, textbook sizes) against each body's trachea.
- **Code:** three.js and meshoptimizer are MIT; pdf.js is Apache-2.0.
- **Where the credits are:**
  - `assets/anatomy/LICENSES.md` and `assets/report_viewer/LICENSES.md`
  - the full licence texts in `assets/licenses/`, registered with Flutter's `LicenseRegistry` in
    `registerBodyLicenses()`
  - the screen's info sheet
- To rebuild the assets, see `tool/anatomy/README.md`.

## Size and performance

| | Male body | Female body |
| --- | --- | --- |
| GLB (meshopt) | 3.8 MB | 4.2 MB |
| Triangles | 514,684 | 597,572 |

- **Release APK:** the new assets add 7.4 MB compressed (10.5 MB uncompressed). This covers both
  bodies, the 0.7 MB viewer bundle and the 1.8 MB pdf.js bundle.
- **Load time:** the model was ready in 1.46 s on a Pixel 8 Pro emulator (API 35), measured by
  `integration_test/body_viewer_test.dart`. It loads only when the screen opens.

## Tests

| What | Command |
| --- | --- |
| Mapping, states, history, sex links, manifest keys | `flutter test test/body_findings_test.dart` |
| Bridge parsing, privacy of messages, commands, URL allow-list | `flutter test test/body_bridge_test.dart` |
| Screen states, taps, controls, timeline, member switch, fallback, text scale | `flutter test test/body_insights_test.dart` |
| Viewer logic (styles, layers, camera, taps) | `cd tool/anatomy && npm test` |
| Real WebView, WebGL and pdf.js on a device | `flutter test integration_test/body_viewer_test.dart -d <emulator>` |

## Known limitations

- The test-to-area links and the organ texts need a clinician's review before release.
- The thyroid is a simplified generated shape. There is no bone-marrow or blood mesh, so
  blood-count results are shown under General.
- Only lab results drive the body. Prescriptions, imaging, surgeries and vaccinations have no
  structured body site yet.
- There is no numeric extraction confidence. The app shows "read from your uploaded report" or
  "typed in"; uploaded values were reviewed by the person before saving.
- 3D needs WebGL. Without it, everything else still works through the area list.
