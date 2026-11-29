import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/models/lab.dart';
import '../lab_format.dart';

/// Accessible status chip combining icon, label, and color (never color alone).
class LabFlagChip extends StatelessWidget {
  final LabResultItem result;

  const LabFlagChip({super.key, required this.result});

  IconData _iconFor(String? flag) => switch (flag) {
        'high' => Icons.arrow_upward_rounded,
        'low' => Icons.arrow_downward_rounded,
        'borderline' => Icons.warning_amber_rounded,
        'in_range' => Icons.check_circle_outline_rounded,
        _ => Icons.help_outline_rounded,
      };

  Color _bgFor(String? flag) => switch (flag) {
        'high' || 'low' => AppColors.errorBg,
        'borderline' => AppColors.warningBg,
        'in_range' => AppColors.successBg,
        _ => AppColors.surfaceMuted,
      };

  @override
  Widget build(BuildContext context) {
    final color = LabFormat.color(result.flag, Theme.of(context).colorScheme);
    final label = LabFormat.chip(result);

    return Semantics(
      label: '${result.name}: $label',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
        decoration: BoxDecoration(
          color: _bgFor(result.flag),
          borderRadius: BorderRadius.circular(AppDimens.radiusPill),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_iconFor(result.flag), size: 12, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: AppTypography.captionSmall.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
