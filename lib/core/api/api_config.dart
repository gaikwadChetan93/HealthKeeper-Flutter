import 'package:flutter/foundation.dart';

/// Where the app finds the Health Keeper API.
///
/// Set at build time:
///   flutter run --dart-define=API_BASE_URL=https://api.example.com
/// Debug builds default to the backend on the developer's machine, which the
/// Android emulator reaches at 10.0.2.2.
///
/// Release (and profile) builds must use https://: sign-in tokens and health
/// records never cross the network unencrypted. The Android build checks this
/// too (android/app/build.gradle.kts) and stops before an app is made. For a
/// release build against a developer's machine only, add
/// --dart-define=ALLOW_HTTP_API=true.
class ApiConfig {
  ApiConfig._();

  static const _fromBuild = String.fromEnvironment('API_BASE_URL');
  static const _allowHttp = bool.fromEnvironment('ALLOW_HTTP_API');

  static String get baseUrl => resolveBaseUrl(
        fromBuild: _fromBuild,
        debug: kDebugMode,
        android: defaultTargetPlatform == TargetPlatform.android,
        allowHttp: _allowHttp,
      );

  /// The rules behind [baseUrl], separate so they can be tested.
  @visibleForTesting
  static String resolveBaseUrl({
    required String fromBuild,
    required bool debug,
    required bool android,
    bool allowHttp = false,
  }) {
    if (fromBuild.isEmpty) {
      if (debug) {
        return android ? 'http://10.0.2.2:8000' : 'http://localhost:8000';
      }
      throw StateError('Build with --dart-define=API_BASE_URL=https://...');
    }
    if (!debug && !allowHttp && !fromBuild.startsWith('https://')) {
      throw StateError(
          'Release builds must use https:// for API_BASE_URL, not $fromBuild');
    }
    return fromBuild;
  }

  /// The sign-in without Google exists only on a local backend, so the
  /// button is shown only in debug builds.
  static bool get showDevSignIn => kDebugMode;

  static const requestTimeout = Duration(seconds: 20);

  /// Report PDFs can take a while on a slow connection.
  static const uploadTimeout = Duration(minutes: 2);
}
