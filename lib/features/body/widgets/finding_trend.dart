import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_typography.dart';
import '../../../core/models/lab.dart';
import '../../../core/state/lab_providers.dart';
import '../../labs/widgets/lab_trend_chart.dart';
import '../body_format.dart';

/// A test's results over time, up to [asOf] when the body shows an earlier day.
class FindingTrend extends ConsumerWidget {
  final String memberId;
  final String testId;
  final DateTime? asOf;

  const FindingTrend(
      {super.key, required this.memberId, required this.testId, this.asOf});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final series =
        ref.watch(labSeriesProvider((memberId: memberId, testId: testId)));
    return series.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (_, __) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child:
            Text('The trend couldn’t be loaded.', style: AppTypography.caption),
      ),
      data: (s) {
        final cut = asOf;
        final shown = cut == null
            ? s
            : LabSeries(
                testId: s.testId,
                name: s.name,
                unit: s.unit,
                decimals: s.decimals,
                guideline: s.guideline,
                about: s.about,
                points: [
                  for (final p in s.points)
                    if (!p.takenOn.isAfter(cut)) p
                ],
              );
        if (shown.points.length < 2) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child:
                Text('Only one result so far.', style: AppTypography.caption),
          );
        }
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: LabTrendChart(series: shown, flagColor: BodyFormat.flagColor),
        );
      },
    );
  }
}
