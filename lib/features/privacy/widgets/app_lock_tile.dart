import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/security/app_lock.dart';
import '../../../core/widgets/load_error_view.dart';
import '../../settings/widgets/settings_item.dart';

/// Turns the app lock on or off for this phone, as a settings row with a switch.
class AppLockTile extends ConsumerWidget {
  const AppLockTile({super.key});

  Future<void> _set(BuildContext context, WidgetRef ref, bool on) async {
    final result = await ref.read(appLockProvider.notifier).setEnabled(on);
    if (!context.mounted) return;
    switch (result) {
      case AppLockResult.notSupported:
        showMessage(context,
            'Set a screen lock (PIN, pattern or fingerprint) on your phone first.');
      case AppLockResult.on:
        showMessage(context, 'App lock is on');
      case AppLockResult.off || AppLockResult.cancelled:
        break;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lock = ref.watch(appLockProvider);
    final onChanged = lock.loaded ? (bool on) => _set(context, ref, on) : null;
    return SettingsItem(
      icon: Icons.lock_outline,
      title: 'App Lock',
      subtitle: 'Fingerprint, face or phone PIN to open the app',
      onTap: onChanged == null ? null : () => onChanged(!lock.enabled),
      trailing: Switch(value: lock.enabled, onChanged: onChanged),
    );
  }
}
