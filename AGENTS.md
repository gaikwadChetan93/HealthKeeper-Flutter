# Repository Guidelines

## Project Structure & Modules

This Flutter app is organized by shared infrastructure and product features. `lib/app/` contains app setup, routing, and theme; `lib/core/` contains API access, models, state, formatting, and reusable widgets; `lib/features/` contains feature-specific screens and widgets (including auth, health records, labs, vitals, and settings). Static files belong in `assets/`; platform runners and configuration live in `android/`, `ios/`, `web/`, `macos/`, `linux/`, and `windows/`. Tests are in `test/`.

## Build, Test, and Development

Run `flutter pub get` to install dependencies, then `flutter run` to launch a debug build. The debug app expects the local Health Keeper API (`10.0.2.2:8000` on Android emulators, `localhost:8000` elsewhere); set another endpoint with `flutter run --dart-define=API_BASE_URL=https://api.example.com`. Use `flutter build apk --release` or `flutter build ios --release` for release builds. Run `flutter analyze` for static checks and `flutter test` for the full test suite; a single file can be run with `flutter test test/vitals_test.dart`.

## Coding Style

Use Dart’s standard formatting with two-space indentation and single-quoted strings. Run `dart format .` before submitting. Follow `analysis_options.yaml` and `flutter_lints`; prefer `const` where applicable and avoid `print`. Use `UpperCamelCase` for types, `lowerCamelCase` for members, and `snake_case.dart` for file names. Keep feature-specific code under its feature directory and shared code under `lib/core/`.

## Testing

Tests use `flutter_test`, with both widget and focused logic tests. Name files `*_test.dart` and keep coverage near the behavior being changed. Add or update tests for user-visible behavior, formatting, API payload handling, and edge cases. Run `flutter test` and `flutter analyze` before opening a pull request.

## Commits and Pull Requests

Recent commits use concise, imperative subjects such as `Add lab results` and `Connect the app to the Health Keeper API`; follow that style and keep each commit focused. Pull requests should explain the change and its rationale, link related issues when available, list validation commands and results, and include screenshots for UI changes. Note any API or configuration changes that require a backend update.

## Configuration and Privacy

Configure non-debug builds with `API_BASE_URL` via `--dart-define`. Do not commit credentials, tokens, or health data. The app sends health records to the API; keep sensitive values out of logs and test fixtures.
