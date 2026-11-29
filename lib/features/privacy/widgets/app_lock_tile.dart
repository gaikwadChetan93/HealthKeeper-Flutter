import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/security/app_lock.dart';
import '../../../core/widgets/load_error_view.dart';

/// Turns the app lock on or off for this phone. Laid out like the other Settings rows.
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
    return InkWell(
      onTap: onChanged == null ? null : () => onChanged(!lock.enabled),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primaryContainer,
              borderRadius: BorderRadius.circular(AppDimens.radiusChip),
            ),
            child: const Icon(Icons.lock_outline,
                color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('App Lock', style: AppTypography.cardTitle),
              Text('Fingerprint, face or phone PIN to open the app',
                  style: AppTypography.caption),
            ]),
          ),
          Switch(value: lock.enabled, onChanged: onChanged),
        ]),
      ),
    );
  }
}
