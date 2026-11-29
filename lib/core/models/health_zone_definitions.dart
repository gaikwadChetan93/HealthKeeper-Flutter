import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';

enum HealthZoneStatus {
  criticalLow,
  warningLow,
  normal,
  warningHigh,
  criticalHigh,
}

extension HealthZoneSeverity on HealthZoneStatus {
  /// 0 normal, 1 a little out, 2 well out of range (either direction).
  int get severity => switch (this) {
        HealthZoneStatus.normal => 0,
        HealthZoneStatus.warningLow || HealthZoneStatus.warningHigh => 1,
        HealthZoneStatus.criticalLow || HealthZoneStatus.criticalHigh => 2,
      };
}

class HealthZone {
  final HealthZoneStatus status;
  final double min;
  final double max;
  final Color color;
  final String label;

  const HealthZone({
    required this.status,
    required this.min,
    required this.max,
    required this.color,
    required this.label,
  });

  bool contains(double value) => value >= min && value <= max;
}

class VitalHealthZones {
  final String vitalName;
  final String unit;
  final List<HealthZone> zones;
  final String description;

  const VitalHealthZones({
    required this.vitalName,
    required this.unit,
    required this.zones,
    this.description = '',
  });

  /// Zones are in ascending order; a value between two zones (99.5 between
  /// 70–99 and 100–125) belongs to the lower one it has passed the start of.
  HealthZone getZoneForValue(double value) {
    for (final zone in zones.reversed) {
      if (value >= zone.min) return zone;
    }
    return zones.first;
  }
}

class HealthZoneDefinitions {
  HealthZoneDefinitions._();

  /// Blood pressure categories of the 2024 ESC Guidelines for the management of
  /// elevated blood pressure and hypertension: non-elevated <120/<70, elevated
  /// 120–139 or 70–89, hypertension ≥140 or ≥90. A reading is in the higher of
  /// its two categories. "Low" (<90/<60) is the usual clinical cut-off for low
  /// blood pressure, not an ESC category.
  static const bloodPressureSource =
      'Blood pressure zones follow the 2024 European Society of Cardiology (ESC) guidelines; '
      '"low" is below 90/60.';

  static const bloodPressureSystolic = VitalHealthZones(
    vitalName: 'Systolic Blood Pressure',
    unit: 'mmHg',
    description: bloodPressureSource,
    zones: [
      HealthZone(
        status: HealthZoneStatus.criticalLow,
        min: 0,
        max: 89,
        color: AppColors.zoneCriticalLow,
        label: 'Low',
      ),
      HealthZone(
        status: HealthZoneStatus.normal,
        min: 90,
        max: 119,
        color: AppColors.zoneNormal,
        label: 'Normal',
      ),
      HealthZone(
        status: HealthZoneStatus.warningHigh,
        min: 120,
        max: 139,
        color: AppColors.zoneWarning,
        label: 'Elevated',
      ),
      HealthZone(
        status: HealthZoneStatus.criticalHigh,
        min: 140,
        max: 300,
        color: AppColors.zoneCriticalHigh,
        label: 'High',
      ),
    ],
  );

  static const bloodPressureDiastolic = VitalHealthZones(
    vitalName: 'Diastolic Blood Pressure',
    unit: 'mmHg',
    description: bloodPressureSource,
    zones: [
      HealthZone(
        status: HealthZoneStatus.criticalLow,
        min: 0,
        max: 59,
        color: AppColors.zoneCriticalLow,
        label: 'Low',
      ),
      HealthZone(
        status: HealthZoneStatus.normal,
        min: 60,
        max: 69,
        color: AppColors.zoneNormal,
        label: 'Normal',
      ),
      HealthZone(
        status: HealthZoneStatus.warningHigh,
        min: 70,
        max: 89,
        color: AppColors.zoneWarning,
        label: 'Elevated',
      ),
      HealthZone(
        status: HealthZoneStatus.criticalHigh,
        min: 90,
        max: 200,
        color: AppColors.zoneCriticalHigh,
        label: 'High',
      ),
    ],
  );

  static const bloodGlucose = VitalHealthZones(
    vitalName: 'Blood Glucose',
    description: 'Ranges for fasting readings (mg/dL).',
    unit: 'mg/dL',
    zones: [
      HealthZone(
        status: HealthZoneStatus.criticalLow,
        min: 0,
        max: 69,
        color: AppColors.zoneCriticalLow,
        label: 'Low',
      ),
      HealthZone(
        status: HealthZoneStatus.normal,
        min: 70,
        max: 99,
        color: AppColors.zoneNormal,
        label: 'In fasting range',
      ),
      HealthZone(
        status: HealthZoneStatus.warningHigh,
        min: 100,
        max: 125,
        color: AppColors.zoneWarning,
        label: 'Above range',
      ),
      HealthZone(
        status: HealthZoneStatus.criticalHigh,
        min: 126,
        max: 500,
        color: AppColors.zoneCriticalHigh,
        label: 'Well above range',
      ),
    ],
  );

  static const heartRate = VitalHealthZones(
    vitalName: 'Heart Rate',
    unit: 'bpm',
    zones: [
      HealthZone(
        status: HealthZoneStatus.criticalLow,
        min: 0,
        max: 49,
        color: AppColors.zoneCriticalLow,
        label: 'Low',
      ),
      HealthZone(
        status: HealthZoneStatus.normal,
        min: 50,
        max: 100,
        color: AppColors.zoneNormal,
        label: 'Normal',
      ),
      HealthZone(
        status: HealthZoneStatus.warningHigh,
        min: 101,
        max: 120,
        color: AppColors.zoneWarning,
        label: 'Elevated',
      ),
      HealthZone(
        status: HealthZoneStatus.criticalHigh,
        min: 121,
        max: 300,
        color: AppColors.zoneCriticalHigh,
        label: 'High',
      ),
    ],
  );

  static const oxygenSaturation = VitalHealthZones(
    vitalName: 'Oxygen Saturation',
    unit: '%',
    zones: [
      HealthZone(
        status: HealthZoneStatus.criticalLow,
        min: 0,
        max: 89,
        color: AppColors.zoneCriticalLow,
        label: 'Critical',
      ),
      HealthZone(
        status: HealthZoneStatus.warningLow,
        min: 90,
        max: 94,
        color: AppColors.zoneWarning,
        label: 'Low',
      ),
      HealthZone(
        status: HealthZoneStatus.normal,
        min: 95,
        max: 100,
        color: AppColors.zoneNormal,
        label: 'Normal',
      ),
    ],
  );
}
