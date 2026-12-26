import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_typography.dart';
import '../../../core/state/lab_providers.dart';
import '../../../core/widgets/hk_section_header.dart';
import '../body_format.dart';

/// Report dates: picking one shows the body as it stood on that day.
class BodyTimeline extends ConsumerWidget {
  final String memberId;
  final DateTime? asOf;
  final ValueChanged<DateTime?> onPick;

  const BodyTimeline(
      {super.key,
      required this.memberId,
      required this.asOf,
      required this.onPick});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reports = ref.watch(labReportsProvider(memberId)).valueOrNull;
    if (reports == null) return const SizedBox.shrink();
    // One entry per day, newest first, with how many results were outside range then.
    final days = <DateTime, int>{};
    for (final r in reports) {
      final d =
          DateTime(r.reportDate.year, r.reportDate.month, r.reportDate.day);
      days[d] = (days[d] ?? 0) + r.flaggedCount;
    }
    final dates = days.keys.toList()..sort((a, b) => b.compareTo(a));
    if (dates.length < 2) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const HkSectionHeader(title: 'Over time'),
        const SizedBox(height: 2),
        Text(
          'Pick a report date to see the body as it was then.',
          style: AppTypography.caption,
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final d in dates)
              ChoiceChip(
                label: Text([
                  if (d == dates.first) 'Latest',
                  BodyFormat.date(d),
                  if (days[d]! > 0) '${days[d]} outside range',
                ].join(' · ')),
                // The latest report date is the same as no date at all.
                selected: d == dates.first ? asOf == null : asOf == d,
                onSelected: (_) => onPick(d == dates.first ? null : d),
              ),
          ],
        ),
      ],
    );
  }
}
