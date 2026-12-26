import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/body/anatomy_areas.dart';
import '../../../core/body/body_view_controller.dart';
import 'body_view_controls.dart';

enum BodyViewerStatus { loading, ready, unsupported }

/// The 3D body with its controls; a plain note when 3D isn't available.
class BodyViewerPanel extends StatelessWidget {
  final BodyViewController viewer;
  final BodyViewerStatus status;
  final bool xray;
  final VoidCallback onToggleXray;
  final VoidCallback? onLayers;
  final ValueChanged<BodyView> onView;
  final ValueChanged<double> onZoom;
  final VoidCallback onReset;

  const BodyViewerPanel({
    super.key,
    required this.viewer,
    required this.status,
    required this.xray,
    required this.onToggleXray,
    required this.onLayers,
    required this.onView,
    required this.onZoom,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.spacingL),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppDimens.radiusCardL),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, -0.2),
              radius: 1.1,
              colors: [Color(0xFFFFFFFF), AppColors.surfaceMuted],
            ),
          ),
          child: status == BodyViewerStatus.unsupported
              ? const _Unsupported()
              : Stack(
                  children: [
                    Positioned.fill(
                      child: Semantics(
                        label: '3D body. Rotate with one finger, pinch to '
                            'zoom. The same information is in the list below.',
                        child: viewer.buildView(context),
                      ),
                    ),
                    if (status == BodyViewerStatus.loading)
                      const Positioned.fill(child: _Loading()),
                    if (status == BodyViewerStatus.ready)
                      Positioned(
                        left: 8,
                        right: 8,
                        bottom: 8,
                        child: BodyViewControls(
                          xray: xray,
                          onToggleXray: onToggleXray,
                          onLayers: onLayers,
                          onView: onView,
                          onZoom: onZoom,
                          onReset: onReset,
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.surfaceMuted.withValues(alpha: 0.85),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(strokeWidth: 2.6),
            ),
            const SizedBox(height: 12),
            Text('Loading the 3D body…', style: AppTypography.caption),
          ],
        ),
      ),
    );
  }
}

class _Unsupported extends StatelessWidget {
  const _Unsupported();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.view_in_ar_outlined,
                size: 36, color: AppColors.textMuted),
            const SizedBox(height: 10),
            Text(
              'The 3D view isn’t available on this device',
              style: AppTypography.cardTitle,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              'Everything it shows is in the lists below.',
              style: AppTypography.caption,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
