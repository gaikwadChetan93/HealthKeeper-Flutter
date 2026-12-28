# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Health Keeper is a Flutter health-tracking app for families. It is a **thin online client** of the Health Keeper API (Python/FastAPI, repo `healthkeeper-backend`, which also holds the local setup instructions). Sign-in, family members, doctors, health records, vitals and lab results are all read from and saved to the API. No health data is kept on the device: only the refresh token and the app-lock setting live in the platform keystore (`flutter_secure_storage`), and `main.dart` deletes leftover export downloads and picked report files at every launch.

`AGENTS.md` has the shared repo guidelines (style, testing, commit and PR expectations); `TODO.md` lists known unscheduled work.

## Build & Run Commands

```bash
flutter pub get            # Install dependencies
flutter run                # Debug: talks to http://10.0.2.2:8000 on the Android emulator, http://localhost:8000 elsewhere
flutter run --dart-define=API_BASE_URL=https://api.example.com   # Point at another API
flutter build apk --release --dart-define=API_BASE_URL=https://...   # Android release
flutter build ios --release --dart-define=API_BASE_URL=https://...   # iOS release
flutter test               # Run all tests
flutter test test/record_format_test.dart                # Single test file
flutter test test/labs_test.dart --plain-name '<name>'   # Single test by name
flutter analyze            # Lint (flutter_lints + single quotes, prefer const, no print)
dart format .              # Format code
```

Release and profile builds **must** use an `https://` `API_BASE_URL`; `ApiConfig` throws otherwise and `android/app/build.gradle.kts` refuses to build. For a release build against a developer machine only, add `--dart-define=ALLOW_HTTP_API=true`.

## Architecture

### Config-driven health module system
The app manages 20 health modules (Blood Pressure, Appointments, Allergies, etc.) through a **config-driven generic framework**:
- `lib/core/config/module_registry.dart` — `DomainConfig` subclass per module (fields, icon, labels, empty state) plus the `ModuleRegistry` map
- `lib/core/models/field_descriptor.dart` — Sealed class with 9 field types (Text, Number, Date, Enum, Measurement, File, etc.)
- `lib/features/health_records/screens/generic_{list,form,detail}_screen.dart` — Shared screens for every module
- `lib/core/records/record_format.dart` — Converts form values ↔ API payload (`toPayload` / `toForm`) and builds list titles/subtitles and detail text per module

Records are generic: `RecordItem` holds the module key and a `payload` map keyed by the module's field keys. The backend validates payloads against the same field definitions (generated from `module_registry.dart` by the backend's `scripts/extract_modules.py`), so **changing a field key, type or enum option here requires regenerating the backend's `definitions.json`**.

**To add a new health module:** Add a `DomainConfig` subclass and registry entry in `module_registry.dart`, regenerate the backend's `definitions.json`, and add title/subtitle cases in `record_format.dart`. No new screens or models needed.

Module categories: `quickHealth` (record modules) and `vitalOverview` (vital modules).

### Features that sit beside the generic framework
- **Lab results** (`lib/features/labs/`, `lab_providers.dart`, `lab_upload_providers.dart`) use their own `/v1/lab-*` endpoints and models (`lab.dart`, `lab_upload.dart`): typed-in reports, per-test trends with guideline bands, and PDF/photo report upload that the server reads and the user reviews. The `lab_result` module still exists in the registry, but the UI sends it to `Routes.labs(...)` instead of the generic screens. Check for `key == 'lab_result'` when touching module lists.
- **Vitals** are saved as ordinary records of the `vitalOverview` modules; the dashboard and trend charts come from `/v1/members/:id/vitals/...` (`vitals_providers.dart`), which take the device time zone so "a day" is the person's day.
- **Doctors** (`doctor_providers.dart`) are real data. A record links to a saved doctor through the module's doctor field (`lib/core/records/doctor_fields.dart`, which mirrors the server's `DOCTOR_FIELDS`); the linked id travels in form state under `_doctorId`.
- **Privacy** (`lib/features/privacy/`, `privacy_providers.dart`, `export_providers.dart`): consents, data export, nominee, privacy contact, account deletion and restore.
- **App lock** (`lib/core/security/`): optional `local_auth` lock that is set per device. `AppLockGate` wraps every route in `app.dart`'s `MaterialApp.router` builder.
- **Body Insights** (`lib/core/body/`, `body_providers.dart`, `lib/features/body/`, `docs/body-insights.md`): lab results on an interactive 3D body.
  - Which tests relate to which body area comes from the server's lab catalog (`body_areas` and per-test `body` links). `anatomy_areas.dart` maps area ids to meshes, and `buildBodyMap` builds the per-area findings and `AreaState`.
  - The 3D view is three.js in a network-free WebView (`assets/anatomy/`, source in `tool/anatomy/`) behind the `BodyViewController` interface. It receives only area ids, states and view commands, never results or names. Tests use `FakeBodyViewController`.
  - Original uploaded reports open in memory only (`SourceReportScreen`; PDFs through pdf.js in a second WebView).
  - Keep it safe: no red, no scores, no diagnoses, and missing data is never shown as healthy. Keep the exact disclaimer (`bodyDisclaimerText`). A change to the mapping needs a clinician's review.
- Paywall/subscription and invite screens are placeholders ("Coming Soon").

### API, sign-in and state — Riverpod
- `lib/core/api/api_client.dart` — HTTP client: bearer token, automatic refresh on 401 (then `onSessionEnded` → sign-in), `ApiException` from the API's error envelope, `If-Match` version on `patch` (the API answers 409 on conflicting edits), `Idempotency-Key` on creates and uploads, multipart `upload`
- `lib/core/api/api_config.dart` — Base URL resolution (testable `resolveBaseUrl`), timeouts
- `lib/core/auth/auth_controller.dart` — Sign-in state (`starting` / `signedOut` / `signedIn` + `/v1/me`), consents, delete account, sign-out (which also signs out of Google). Debug builds also offer a **dev sign-in** (`/v1/auth/dev-token`, accepted only by a backend running with `HK_ENV=local`). Builds made with `--dart-define=TEST_SIGN_IN=true`, and debug builds against an https API, instead offer the server's **test accounts** (`/v1/auth/test-token`, username and password, on only while the backend has `HK_TEST_PASSWORD`). Never set `TEST_SIGN_IN` for a store build.
- `lib/core/auth/google_auth.dart` — Sign in with Google (`google_sign_in`): account picker → Google ID token → `/v1/auth/token`. App ID `com.truezen.healthkeeper` (Android and iOS). Client IDs are from the Google Cloud project `healthkeeper-prod`; each Android signing key's SHA-1 (every developer's debug key, upload key, Play app signing key) must be registered there for sign-in to work. While the consent screen is in Testing, only listed test users can sign in.
- `lib/core/state/api_providers.dart` — `membersProvider`, `recordsProvider((memberId, module, query))` with paging, `recordProvider(id)`, `summaryProvider(memberId)`, `recordActionsProvider`
- `RecordActions` (create/update/delete) invalidates every provider that derives from records: lists, summary, vitals, doctors and doctor records. **A new provider that depends on records must be added to that invalidation list.**
- List providers watch `authProvider.select((s) => s.me?.id)` so they reload for another account.
- `lib/core/state/form_state_notifier.dart` — Form data + validation state (server field errors via `setErrors`)
- State pattern: `AsyncValue<List<T>>` → `.when(loading: ..., error: ..., data: ...)`, empty = data with empty list; `LoadErrorView` for errors

### Navigation — GoRouter
- `lib/app/router.dart` — Route definitions. `authRedirect` (unit-tested in `test/auth_redirect_test.dart`) sends people splash → welcome/sign-in → consent → create profile → app. There is no guest mode.
- `lib/app/route_constants.dart` — `Routes` constants and path builders. Use them instead of string paths.
- `ShellRoute` with a 4-tab bottom nav: Home, Records, Vitals, Settings. Family, Doctors and all detail/form screens are top-level routes pushed over the shell.
- `/health/:moduleKey/:memberId` (+ `/add`, `/edit/:recordId`, `/health/:moduleKey/detail/:recordId`) serve all generic modules.

### Theme and layout
- Light only for now: `ThemeModeNotifier` starts on `ThemeMode.light`; dark appears only on splash and welcome (see `TODO.md` before attempting dark mode, an earlier attempt was reverted).
- Brand: Midnight Navy and Clinical Teal (`AppColors.primary` = #0F766E) from `lib/features/auth/theme/hk_brand_tokens.dart`, extended in `lib/app/theme/app_colors.dart`. Use `AppColors` roles rather than raw colours.
- `vital_module_colors.dart` / `record_category_colors.dart` — per-module colour pairs; `app_dimens.dart` — spacing, radius, elevation.
- Font is Manrope via `google_fonts`, preloaded in `main.dart` before the first frame because `FillOrScroll` screens measure text up front.
- Screens must survive large system text sizes and Android 3-button navigation: use `FillOrScroll` for fill-the-screen layouts; the app shell keeps content above the system nav bar.

### Tests
Widget tests override Riverpod providers instead of hitting the API: `authProvider.overrideWith(...)`, fake notifier subclasses (e.g. `_FakeMembersNotifier extends MembersNotifier`), or `labCatalogProvider.overrideWith(...)`. `test/redesign_qa_test.dart` has a `_wrapScreen` helper that mounts a screen with a stub `GoRouter` and a configurable text scale; copy that pattern for new screen tests.

### Key conventions
- Widgets must stay under 250 lines — extract sub-widgets
- All models use `const` constructors and hand-written `fromJson`, no Freezed or code generation
- Half-width field pairing in `GenericFormScreen`: consecutive `LayoutWidth.half` fields render side-by-side in a Row
- IDs from the API are UUID strings (members, records, doctors, reports, uploads).
- Family members must be 18+ for now; adding someone other than yourself needs the attestation checkbox.
- Keep health data out of logs, test fixtures and local files.
