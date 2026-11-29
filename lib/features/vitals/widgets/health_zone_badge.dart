import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/models/health_zone_definitions.dart';

/// Accessible status pill combining icon, label, and semantic color (never
/// relying on colour alone to communicate out-of-range measurements).
class HealthZoneBadge extends StatelessWidget {
  final VitalHealthZones zones;
  final double value;
  final bool compact;

  /// A second reading judged together with the first (blood pressure's diastolic):
  /// the badge shows whichever of the two is further out of range.
  final VitalHealthZones? secondaryZones;
  final double? secondaryValue;

  const HealthZoneBadge({
    super.key,
    required this.zones,
    required this.value,
    this.compact = false,
    this.secondaryZones,
    this.secondaryValue,
  });

  IconData _iconFor(HealthZoneStatus status) => switch (status) {
        HealthZoneStatus.normal => Icons.check_circle_outline_rounded,
        HealthZoneStatus.warningLow ||
        HealthZoneStatus.criticalLow =>
          Icons.arrow_downward_rounded,
        HealthZoneStatus.warningHigh => Icons.trending_up_rounded,
        HealthZoneStatus.criticalHigh => Icons.priority_high_rounded,
      };

  Color _bgFor(HealthZoneStatus status) => switch (status) {
        HealthZoneStatus.normal => AppColors.successBg,
        HealthZoneStatus.warningLow ||
        HealthZoneStatus.warningHigh =>
          AppColors.warningBg,
        HealthZoneStatus.criticalLow ||
        HealthZoneStatus.criticalHigh =>
          AppColors.errorBg,
      };

  @override
  Widget build(BuildContext context) {
    var zone = zones.getZoneForValue(value);
    var from = zones;
    if (secondaryZones != null && secondaryValue != null) {
      final second = secondaryZones!.getZoneForValue(secondaryValue!);
      if (second.status.severity > zone.status.severity) {
        zone = second;
        from = secondaryZones!;
      }
    }

    return Semantics(
      label: '${from.vitalName}: ${zone.label}',
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8 : 11,
          vertical: compact ? 3 : 5,
        ),
        decoration: BoxDecoration(
          color: _bgFor(zone.status),
          borderRadius: BorderRadius.circular(AppDimens.radiusPill),
          border: Border.all(color: zone.color.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _iconFor(zone.status),
              size: compact ? 12 : 14,
              color: zone.color,
            ),
            const SizedBox(width: 5),
            Text(
              zone.label,
              style: AppTypography.captionSmall.copyWith(
                color: zone.color,
                fontSize: compact ? 10.5 : 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
