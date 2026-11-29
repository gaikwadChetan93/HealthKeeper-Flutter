import 'package:flutter/material.dart';

import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/models/chart_models.dart';
import '../../../core/widgets/hk_card.dart';

class VitalsStatsSummary extends StatelessWidget {
  final VitalsStats stats;

  const VitalsStatsSummary({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _StatCard(label: 'MIN', value: stats.min, unit: stats.unit),
        const SizedBox(width: 8),
        _StatCard(label: 'MAX', value: stats.max, unit: stats.unit),
        const SizedBox(width: 8),
        _StatCard(label: 'AVG', value: stats.average, unit: stats.unit),
        const SizedBox(width: 8),
        _StatCard(label: 'LAST', value: stats.lastValue, unit: stats.unit),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final double value;
  final String unit;

  const _StatCard({
    required this.label,
    required this.value,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: HkCard(
        radius: AppDimens.radiusTileS,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        showShadow: false,
        child: Column(
          children: [
            Text(label, style: AppTypography.eyebrow),
            const SizedBox(height: 5),
            Text(
              value.toStringAsFixed(value == value.roundToDouble() ? 0 : 1),
              style: AppTypography.metricSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (unit.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                unit,
                style: AppTypography.captionSmall.copyWith(fontSize: 10),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
