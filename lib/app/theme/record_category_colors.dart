import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Per-category accent colour for the 10 quick-health record modules.
class RecordCategoryColors {
  RecordCategoryColors._();

  static const _hueMap = <String, Color>{
    'medical_visit': AppColors.hueOxygen,
    'appointment': AppColors.blueAccent,
    'allergy': AppColors.hueTemperature,
    'vaccine': AppColors.hueActivity,
    'medication': AppColors.hueGlucose,
    'prescription': AppColors.primary,
    'lab_result': AppColors.hueHydration,
    'medical_history': AppColors.hueDocument,
    'surgery': AppColors.hueBloodPressure,
    'radiology_result': AppColors.hueSleep,
  };

  static Color getHue(String moduleKey) =>
      _hueMap[moduleKey] ?? AppColors.hueDocument;
}
