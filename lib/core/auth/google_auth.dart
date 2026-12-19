import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Sign in with Google: shows Google's account picker and returns the ID token
/// that the Health Keeper API exchanges for its own tokens (/v1/auth/token).
///
/// The client IDs are public identifiers, not secrets. They belong to the
/// Google Cloud project `healthkeeper-prod` (Google Auth Platform > Clients):
/// - the Web client is the server's: Google issues ID tokens for it, and the
///   API accepts only tokens issued to the IDs in HK_GOOGLE_CLIENT_IDS;
/// - the iOS client is also set in ios/Runner/Info.plist (URL scheme);
/// - the Android client has no ID in code: Google matches the app by package
///   name (com.truezen.healthkeeper) and signing-key SHA-1, which must be
///   registered for every key that signs the app (each developer's debug key,
///   the upload key, and Play's app signing key).
class GoogleAuth {
  GoogleAuth._();

  static const serverClientId =
      '462954228212-lcikg7fi5otm2p1oae01q49o1ju6g48i.apps.googleusercontent.com';
  static const iosClientId =
      '462954228212-ntr4qhb2dla3c66rmcnav32ctj215l73.apps.googleusercontent.com';

  static Future<void>? _ready;

  static Future<void> _init() {
    return _ready ??= GoogleSignIn.instance
        .initialize(
      clientId:
          defaultTargetPlatform == TargetPlatform.iOS ? iosClientId : null,
      serverClientId: serverClientId,
    )
        .catchError((Object e) {
      _ready = null; // try again next time
      throw e;
    });
  }

  /// The Google ID token, or null if the person closed the account picker.
  static Future<String?> signIn() async {
    await _init();
    try {
      final account = await GoogleSignIn.instance.authenticate();
      final token = account.authentication.idToken;
      if (token == null) {
        throw const GoogleAuthException(
            'Google didn’t return a sign-in token.');
      }
      return token;
    } on GoogleSignInException catch (e) {
      switch (e.code) {
        case GoogleSignInExceptionCode.canceled:
          return null;
        case GoogleSignInExceptionCode.interrupted:
        case GoogleSignInExceptionCode.uiUnavailable:
          throw const GoogleAuthException(
              'Google sign-in was interrupted. Please try again.');
        default:
          debugPrint('Google sign-in failed: ${e.code} ${e.description}');
          throw const GoogleAuthException(
              'Couldn’t sign in with Google. Check your connection and try again.');
      }
    }
  }

  /// Forgets the Google account on this device, so the next sign-in shows the
  /// account picker again. Never fails: signing out of Health Keeper must work
  /// even if Google can't be reached.
  static Future<void> signOut() async {
    try {
      await _init();
      await GoogleSignIn.instance.signOut();
    } catch (e) {
      debugPrint('Google sign-out: $e');
    }
  }
}

class GoogleAuthException implements Exception {
  final String message;
  const GoogleAuthException(this.message);

  @override
  String toString() => message;
}
