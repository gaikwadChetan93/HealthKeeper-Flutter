import 'package:flutter/material.dart';

import 'app_colors.dart';

class VitalColors {
  final Color backgroundColor;
  final Color iconTint;

  const VitalColors({
    required this.backgroundColor,
    required this.iconTint,
  });
}

/// Per-vital and per-module accent colours harmonized with the Clinical Navy,
/// Teal, and Sapphire palette.
class VitalModuleColors {
  VitalModuleColors._();

  static const _colorMap = <String, VitalColors>{
    // Vitals
    'blood_pressure': VitalColors(
      backgroundColor: Color(0xFFFEE2E2),
      iconTint: AppColors.hueBloodPressure,
    ),
    'heart_rate': VitalColors(
      backgroundColor: Color(0xFFFFE4E6),
      iconTint: AppColors.hueHeartRate,
    ),
    'blood_glucose': VitalColors(
      backgroundColor: Color(0xFFF3E8FF),
      iconTint: AppColors.hueGlucose,
    ),
    'oxygen_saturation': VitalColors(
      backgroundColor: Color(0xFFE0F2FE),
      iconTint: AppColors.hueOxygen,
    ),
    'weight': VitalColors(
      backgroundColor: Color(0xFFE6F4F1),
      iconTint: AppColors.hueWeight,
    ),
    'height': VitalColors(
      backgroundColor: Color(0xFFE6F4F1),
      iconTint: AppColors.hueWeight,
    ),
    'temperature': VitalColors(
      backgroundColor: Color(0xFFFEF3C7),
      iconTint: AppColors.hueTemperature,
    ),
    'sleep': VitalColors(
      backgroundColor: Color(0xFFE0E7FF),
      iconTint: AppColors.hueSleep,
    ),
    'hydration': VitalColors(
      backgroundColor: Color(0xFFCFFAFE),
      iconTint: AppColors.hueHydration,
    ),
    'exercise': VitalColors(
      backgroundColor: Color(0xFFD1FAE5),
      iconTint: AppColors.hueActivity,
    ),
    // Quick-health record modules
    'medical_visit': VitalColors(
      backgroundColor: Color(0xFFE0F2FE),
      iconTint: AppColors.hueOxygen,
    ),
    'appointment': VitalColors(
      backgroundColor: Color(0xFFEFF6FF),
      iconTint: AppColors.blueAccent,
    ),
    'allergy': VitalColors(
      backgroundColor: Color(0xFFFEF3C7),
      iconTint: AppColors.hueTemperature,
    ),
    'vaccine': VitalColors(
      backgroundColor: Color(0xFFD1FAE5),
      iconTint: AppColors.hueActivity,
    ),
    'medication': VitalColors(
      backgroundColor: Color(0xFFF3E8FF),
      iconTint: AppColors.hueGlucose,
    ),
    'prescription': VitalColors(
      backgroundColor: Color(0xFFE6F4F1),
      iconTint: AppColors.primary,
    ),
    'lab_result': VitalColors(
      backgroundColor: Color(0xFFCFFAFE),
      iconTint: AppColors.hueHydration,
    ),
    'medical_history': VitalColors(
      backgroundColor: Color(0xFFF1F5F9),
      iconTint: AppColors.hueDocument,
    ),
    'surgery': VitalColors(
      backgroundColor: Color(0xFFFEE2E2),
      iconTint: AppColors.hueBloodPressure,
    ),
    'radiology_result': VitalColors(
      backgroundColor: Color(0xFFE0E7FF),
      iconTint: AppColors.hueSleep,
    ),
  };

  static const _defaultColors = VitalColors(
    backgroundColor: AppColors.surfaceMuted,
    iconTint: AppColors.textMuted3,
  );

  static Color getBackgroundColor(String moduleKey) =>
      _colorMap[moduleKey]?.backgroundColor ?? _defaultColors.backgroundColor;

  static Color getIconTint(String moduleKey) =>
      _colorMap[moduleKey]?.iconTint ?? _defaultColors.iconTint;

  static VitalColors getColors(String moduleKey) =>
      _colorMap[moduleKey] ?? _defaultColors;
}
