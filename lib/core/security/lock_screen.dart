import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_lock.dart';

/// Covers the whole app while it's locked (or while the lock setting is still being
/// read), and asks to unlock as soon as it appears.
class AppLockGate extends ConsumerStatefulWidget {
  final Widget child;

  const AppLockGate({super.key, required this.child});

  @override
  ConsumerState<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends ConsumerState<AppLockGate> {
  bool _prompted = false;

  @override
  Widget build(BuildContext context) {
    final lock = ref.watch(appLockProvider);
    final covered = !lock.loaded || (lock.enabled && lock.locked);
    if (!covered) {
      _prompted = false;
    } else if (lock.loaded && !_prompted) {
      _prompted = true;
      WidgetsBinding.instance.addPostFrameCallback(
          (_) => ref.read(appLockProvider.notifier).unlock());
    }
    return Stack(children: [
      widget.child,
      if (covered) Positioned.fill(child: _LockScreen(ready: lock.loaded)),
    ]);
  }
}

class _LockScreen extends ConsumerWidget {
  final bool ready;

  const _LockScreen({required this.ready});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surface,
      child: !ready
          ? const SizedBox.expand()
          : SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.lock_outline,
                        size: 56, color: theme.colorScheme.primary),
                    const SizedBox(height: 16),
                    Text('Health Keeper is locked',
                        style: theme.textTheme.titleLarge),
                    const SizedBox(height: 8),
                    Text('Use your fingerprint, face or phone PIN to open it.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant)),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: () =>
                          ref.read(appLockProvider.notifier).unlock(),
                      icon: const Icon(Icons.fingerprint),
                      label: const Text('Unlock'),
                    ),
                  ]),
                ),
              ),
            ),
    );
  }
}
