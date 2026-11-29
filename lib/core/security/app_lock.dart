import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

/// App lock: when turned on, the app asks for the phone's fingerprint, face or PIN when it
/// opens and when it comes back after a minute in the background. The choice is kept on
/// this device only (a phone shared with family may need it; another may not).
class AppLockState {
  /// Read from the device yet? Until then the app stays covered.
  final bool loaded;
  final bool enabled;
  final bool locked;

  const AppLockState(
      {required this.loaded, required this.enabled, required this.locked});

  AppLockState copyWith({bool? loaded, bool? enabled, bool? locked}) =>
      AppLockState(
        loaded: loaded ?? this.loaded,
        enabled: enabled ?? this.enabled,
        locked: locked ?? this.locked,
      );
}

/// What happened when turning the lock on.
enum AppLockResult { on, off, notSupported, cancelled }

final appLockProvider = StateNotifierProvider<AppLockController, AppLockState>(
    (ref) => AppLockController());

class AppLockController extends StateNotifier<AppLockState>
    with WidgetsBindingObserver {
  static const _key = 'app_lock_enabled';
  static const lockAfter = Duration(minutes: 1);

  final _storage = const FlutterSecureStorage();
  final _auth = LocalAuthentication();
  DateTime? _leftAt;
  // The fingerprint / PIN prompt itself sends the app to the background; that mustn't lock it.
  bool _authenticating = false;

  AppLockController()
      : super(const AppLockState(loaded: false, enabled: false, locked: true)) {
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  Future<void> _load() async {
    var on = false;
    try {
      on = await _storage.read(key: _key) == 'true';
    } catch (_) {}
    if (mounted) state = AppLockState(loaded: true, enabled: on, locked: on);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (!state.enabled || _authenticating) return;
    if (s == AppLifecycleState.paused || s == AppLifecycleState.hidden) {
      _leftAt ??= DateTime.now();
    } else if (s == AppLifecycleState.resumed) {
      final left = _leftAt;
      _leftAt = null;
      if (left != null && DateTime.now().difference(left) >= lockAfter) {
        state = state.copyWith(locked: true);
      }
    }
  }

  Future<bool> _authenticate(String reason) async {
    _authenticating = true;
    try {
      return await _auth.authenticate(
          localizedReason: reason, persistAcrossBackgrounding: true);
    } catch (_) {
      return false;
    } finally {
      _authenticating = false;
      _leftAt = null;
    }
  }

  Future<void> unlock() async {
    if (await _authenticate('Unlock Health Keeper')) {
      state = state.copyWith(locked: false);
    }
  }

  /// Turning it on asks for the fingerprint / PIN once, so nobody locks themselves out.
  Future<AppLockResult> setEnabled(bool on) async {
    if (on) {
      if (!await _auth.isDeviceSupported()) return AppLockResult.notSupported;
      if (!await _authenticate('Confirm it’s you to turn on app lock')) {
        return AppLockResult.cancelled;
      }
    }
    await _storage.write(key: _key, value: on ? 'true' : 'false');
    state = state.copyWith(enabled: on, locked: false);
    return on ? AppLockResult.on : AppLockResult.off;
  }
}
