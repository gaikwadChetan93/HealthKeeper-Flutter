import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/route_constants.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/body/body_findings.dart';
import '../../../core/models/lab.dart';
import '../../../core/state/lab_providers.dart';
import '../../../core/widgets/hk_card.dart';
import '../../labs/lab_format.dart';
import '../body_format.dart';
import 'body_view_controls.dart';
import 'finding_trend.dart';

/// One result on an area: the value and its range, where and when it came from, how it
/// compares with before, why the test is linked here, and the way to the report.
class BodyFindingCard extends ConsumerStatefulWidget {
  final String memberId;
  final BodyFinding finding;
  final DateTime? asOf;

  const BodyFindingCard({
    super.key,
    required this.memberId,
    required this.finding,
    required this.asOf,
  });

  @override
  ConsumerState<BodyFindingCard> createState() => _BodyFindingCardState();
}

class _BodyFindingCardState extends ConsumerState<BodyFindingCard> {
  bool _trend = false;

  @override
  Widget build(BuildContext context) {
    final f = widget.finding;
    final t = f.summary;
    final r = f.latest;
    final report = ref
        .watch(labReportsProvider(widget.memberId))
        .valueOrNull
        ?.where((x) => x.id == r.reportId)
        .firstOrNull;
    final original = BodyFormat.original(r);
    final previous = BodyFormat.previous(t);

    return HkCard(
      showShadow: false,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(t.name, style: AppTypography.cardTitle)),
              const SizedBox(width: 8),
              BodyChip(
                  text: BodyFormat.flag(r),
                  color: BodyFormat.flagColor(r.flag)),
            ],
          ),
          const SizedBox(height: 6),
          Text(LabFormat.value(r), style: AppTypography.metricMedium),
          if (original != null) Text(original, style: AppTypography.caption),
          const SizedBox(height: 4),
          Text(LabFormat.rangeText(r), style: AppTypography.caption),
          Text(_source(r, report), style: AppTypography.caption),
          if (previous != null) Text(previous, style: AppTypography.caption),
          _Markers(finding: f),
          const SizedBox(height: 8),
          _Why(text: f.link.why),
          Wrap(
            spacing: 4,
            children: [
              if (t.count > 1)
                TextButton.icon(
                  onPressed: () => setState(() => _trend = !_trend),
                  icon: Icon(_trend
                      ? Icons.expand_less_rounded
                      : Icons.show_chart_rounded),
                  label: Text(_trend ? 'Hide trend' : 'Trend'),
                ),
              TextButton.icon(
                onPressed: () => context.push(Routes.labReport(r.reportId)),
                icon: const Icon(Icons.description_outlined),
                label: const Text('Report'),
              ),
              if (report?.sourceFile != null)
                TextButton.icon(
                  onPressed: () => context.push(Routes.labSource(r.reportId)),
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                  label: const Text('Original'),
                ),
              TextButton(
                onPressed: () =>
                    context.push(Routes.labTest(widget.memberId, t.testId)),
                child: const Text('All results'),
              ),
            ],
          ),
          if (_trend)
            FindingTrend(
                memberId: widget.memberId, testId: t.testId, asOf: widget.asOf),
        ],
      ),
    );
  }

  static String _source(LabResultItem r, LabReport? report) {
    final from = switch (report) {
      null => '',
      LabReport(isFromUpload: true) => ' · read from your uploaded report',
      _ => ' · typed in',
    };
    final lab = report?.labName == null ? '' : ' · ${report!.labName}';
    return 'Taken ${BodyFormat.date(r.takenOn)}$lab$from';
  }
}

class _Markers extends StatelessWidget {
  final BodyFinding finding;
  const _Markers({required this.finding});

  @override
  Widget build(BuildContext context) {
    final f = finding;
    final total = f.summary.history?.flaggedCount;
    final chips = <Widget>[
      if (f.isRecurring)
        BodyChip(
          text: total == null
              ? 'Also outside range before'
              : 'Outside range in $total of ${f.summary.count} results',
          color: AppColors.bodyAttentionText,
        ),
      if (f.isBackInRange)
        const BodyChip(text: 'Back in range', color: AppColors.primary),
      if (!f.isOutside && !f.isBackInRange && f.earlierOutside > 0)
        const BodyChip(
            text: 'Earlier outside range', color: AppColors.bodyHistory),
    ];
    if (chips.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(spacing: 6, runSpacing: 6, children: chips),
    );
  }
}

class _Why extends StatelessWidget {
  final String text;
  const _Why({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text.rich(
        TextSpan(children: [
          TextSpan(
            text: 'Why it’s linked: ',
            style: AppTypography.caption
                .copyWith(fontWeight: FontWeight.w700, color: AppColors.ink),
          ),
          TextSpan(text: text),
        ]),
        style: AppTypography.caption,
      ),
    );
  }
}
