import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../app/theme/app_colors.dart';
import '../../core/body/body_findings.dart';
import '../../core/models/lab.dart';
import '../labs/lab_format.dart';

/// Display text and colours for Body Insights. Results are described against their range
/// ("outside the lab's range"), never as a judgement on an organ.
class BodyFormat {
  BodyFormat._();

  static String date(DateTime d) => DateFormat('d MMM yyyy').format(d);

  static Color stateColor(AreaState s) => switch (s) {
        AreaState.attention || AreaState.related => AppColors.bodyAttention,
        AreaState.history => AppColors.bodyHistory,
        AreaState.info => AppColors.bodyInfo,
        AreaState.none => AppColors.bodyNeutral,
      };

  /// One line under an area's name in the list.
  static String areaSummary(AreaFindings a) {
    final all = a.all;
    final n = all.length;
    final tests = n == 1 ? '1 test' : '$n tests';
    switch (a.state) {
      case AreaState.none:
        return 'No linked results yet';
      case AreaState.attention:
        return '${a.outsideCount} of $tests outside range';
      case AreaState.related:
        return '${a.outsideCount} related marker'
            '${a.outsideCount == 1 ? '' : 's'} outside range';
      case AreaState.history:
        return 'None outside range now · earlier results were';
      case AreaState.info:
        final noRange = all.where((f) => f.latest.flag == null).length;
        if (noRange == n) return '$tests · no range to compare';
        if (noRange > 0) return '$tests · $noRange without a range';
        return n == 1 ? '1 test in range' : '$n tests in range';
    }
  }

  /// Short flag text, e.g. "High", "Above range", "In range", "No range".
  static String flag(LabResultItem r) => LabFormat.chip(r);

  /// Amber for outside range; no red anywhere in Body Insights.
  static Color flagColor(String? flag) => switch (flag) {
        'high' || 'low' || 'borderline' => AppColors.bodyAttentionText,
        'in_range' => AppColors.success,
        _ => AppColors.textMuted,
      };

  /// The value as it appeared on the report, when it was given in another unit.
  static String? original(LabResultItem r) => LabFormat.normUnit(
              r.enteredUnit) ==
          LabFormat.normUnit(r.unit)
      ? null
      : 'On the report: ${LabFormat.number(r.enteredValue, 2)} ${r.enteredUnit}';

  /// "Before: 52 U/L on 1 Jan 2025 · outside range".
  static String? previous(LabTestSummary t) {
    final v = t.previousValue;
    if (v == null) return null;
    final when =
        t.previousTakenOn == null ? '' : ' on ${date(t.previousTakenOn!)}';
    final flag = switch (t.previousFlag) {
      'high' || 'low' || 'borderline' => ' · outside range',
      'in_range' => ' · in range',
      _ => '',
    };
    return 'Before: ${LabFormat.number(v, t.latest.decimals + 1)} '
        '${t.latest.unit}$when$flag';
  }
}
