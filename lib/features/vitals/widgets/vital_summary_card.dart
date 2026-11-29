import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_typography.dart';
import '../../../app/theme/vital_module_colors.dart';
import '../../../core/config/module_registry.dart';
import '../../../core/models/vital_series.dart';
import '../../../core/widgets/hk_card.dart';
import '../config/vital_chart_config.dart';
import '../vital_format.dart';
import 'health_zone_badge.dart';
import 'sparkline.dart';

/// Vital card on Vitals Dashboard: latest reading, accessible zone pill,
/// 30-day sparkline, and period comparison.
class VitalSummaryCard extends StatelessWidget {
  final VitalSummary summary;
  final VoidCallback onTap;

  const VitalSummaryCard({
    super.key,
    required this.summary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final module = ModuleRegistry.getModuleByKey(summary.module);
    final config = VitalChartConfig.getConfig(summary.module);
    final colors = VitalModuleColors.getColors(summary.module);
    final primary = summary.metrics.first;
    final decimals = config?.decimalPlaces ?? 1;
    final zones = config?.healthZones;
    // Blood pressure: the diastolic counts too (the reading takes the higher category).
    final second = summary.metrics.length > 1 ? summary.metrics[1] : null;
    final secondLatest =
        second == null ? null : summary.latestValues[second.key];
    final latest = summary.latestValues[primary.key];
    final sparkValues = [
      for (final p in summary.sparkline) p.values[primary.key],
    ].whereType<double>().toList();
    final change = summary.stats[primary.key]?.changeVsPrevious;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.spacingL,
        vertical: 5,
      ),
      child: HkCard(
        radius: AppDimens.radiusTile,
        padding: const EdgeInsets.all(14),
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: colors.backgroundColor,
                    borderRadius: BorderRadius.circular(AppDimens.radiusChip),
                  ),
                  child: Icon(
                    module?.icon ?? Icons.monitor_heart_outlined,
                    color: colors.iconTint,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        module?.domainName ?? summary.module,
                        style: AppTypography.cardTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        summary.hasReadings
                            ? VitalFormat.when(summary.latestDate!)
                            : 'No readings yet — tap to log',
                        style: AppTypography.caption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (summary.hasReadings && sparkValues.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Sparkline(
                    values: sparkValues,
                    color: colors.iconTint,
                    width: 68,
                    height: 30,
                  ),
                ],
                const SizedBox(width: 4),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textFaint,
                ),
              ],
            ),
            if (summary.hasReadings) ...[
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: VitalFormat.values(
                                  summary.metrics,
                                  summary.latestValues,
                                  decimals: decimals,
                                ),
                                style: AppTypography.metricMedium,
                              ),
                              TextSpan(
                                text: ' ${VitalFormat.unit(summary.metrics)}',
                                style: AppTypography.caption,
                              ),
                            ],
                          ),
                        ),
                        if (zones != null && latest != null)
                          HealthZoneBadge(
                            zones: zones,
                            value: latest,
                            compact: true,
                            secondaryZones: config?.secondaryHealthZones,
                            secondaryValue: secondLatest,
                          ),
                      ],
                    ),
                  ),
                  if (change != null) ...[
                    const SizedBox(width: 8),
                    Text(
                      '${VitalFormat.change(change, decimals: decimals)} vs 30d',
                      style: AppTypography.captionSmall,
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
