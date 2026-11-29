import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/models/chart_models.dart';
import '../../../core/models/vital_series.dart';
import '../../../core/widgets/hk_card.dart';
import '../config/vital_chart_config.dart';
import '../vital_format.dart';
import 'health_zone_badge.dart';

/// Top of the trend screen: latest reading with accessible zone pill,
/// timestamp, and period-over-period average comparison.
class TrendHeaderCard extends StatelessWidget {
  final VitalSeries series;
  final VitalChartConfig? config;
  final TimeRange range;

  const TrendHeaderCard({
    super.key,
    required this.series,
    required this.config,
    required this.range,
  });

  @override
  Widget build(BuildContext context) {
    final metrics = series.metrics;
    final decimals = config?.decimalPlaces ?? 1;
    final latest = {
      for (final m in metrics)
        if (series.stats[m.key]?.latest != null)
          m.key: series.stats[m.key]!.latest!,
    };
    final avg = {
      for (final m in metrics)
        if (series.stats[m.key]?.avg != null) m.key: series.stats[m.key]!.avg!,
    };
    final primary = series.stats[metrics.first.key];
    final change = primary?.changeVsPrevious;
    final sumMetric = metrics.first.isSum;

    return HkCard(
      large: true,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                (sumMetric ? 'LATEST DAY' : 'LATEST READING'),
                style: AppTypography.eyebrow,
              ),
              const Spacer(),
              if (series.points.isNotEmpty)
                Text(
                  VitalFormat.when(series.points.last.date),
                  style: AppTypography.captionSmall,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: VitalFormat.values(metrics, latest, decimals: decimals),
                  style: AppTypography.metricHero.copyWith(fontSize: 36),
                ),
                TextSpan(
                  text: ' ${VitalFormat.unit(metrics)}',
                  style: AppTypography.bodySecondary,
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (var i = 0; i < metrics.length; i++)
                if (config?.zonesFor(i) != null &&
                    latest[metrics[i].key] != null)
                  _labelled(
                    metrics.length > 1 ? metrics[i].label : null,
                    HealthZoneBadge(
                      zones: config!.zonesFor(i)!,
                      value: latest[metrics[i].key]!,
                    ),
                  ),
            ],
          ),
          const Divider(height: AppDimens.spacingXL),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sumMetric ? 'Average per day' : 'Period average',
                      style: AppTypography.caption,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${VitalFormat.values(metrics, avg, decimals: decimals)} ${VitalFormat.unit(metrics)}',
                      style: AppTypography.metricSmall,
                    ),
                  ],
                ),
              ),
              if (change != null && range.days != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'vs previous ${range.days}d',
                      style: AppTypography.caption,
                    ),
                    const SizedBox(height: 2),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          change.abs() < 0.05
                              ? Icons.trending_flat_rounded
                              : (change > 0
                                  ? Icons.trending_up_rounded
                                  : Icons.trending_down_rounded),
                          size: 18,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          VitalFormat.change(change, decimals: decimals),
                          style: AppTypography.metricSmall.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _labelled(String? label, Widget badge) {
    if (label == null) return badge;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('$label ', style: AppTypography.captionSmall),
        badge,
      ],
    );
  }
}
