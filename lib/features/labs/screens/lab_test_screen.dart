import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/route_constants.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/models/lab.dart';
import '../../../core/state/api_providers.dart';
import '../../../core/state/lab_providers.dart';
import '../../../core/widgets/hk_card.dart';
import '../../../core/widgets/hk_section_header.dart';
import '../../../core/widgets/load_error_view.dart';
import '../../../core/widgets/standard_app_header.dart';
import '../lab_format.dart';
import '../widgets/lab_flag_chip.dart';
import '../widgets/lab_result_tile.dart';
import '../widgets/lab_test_about_card.dart';
import '../widgets/lab_trend_chart.dart';

/// One test over time: latest result, chart, and every result.
class LabTestScreen extends ConsumerWidget {
  final String memberId;
  final String testId;

  const LabTestScreen({
    super.key,
    required this.memberId,
    required this.testId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final key = (memberId: memberId, testId: testId);
    final series = ref.watch(labSeriesProvider(key));
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          StandardAppHeader(
            title: series.valueOrNull?.name ?? 'Lab Test',
            onBack: () => context.pop(),
            actions: [
              if (_bodyArea(ref) case final area?)
                IconButton(
                  tooltip: 'Show on the body',
                  icon: const Icon(Icons.accessibility_new_rounded),
                  onPressed: () =>
                      context.push(Routes.body(memberId, area: area)),
                ),
            ],
          ),
          Expanded(
            child: series.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => LoadErrorView(
                error: e,
                onRetry: () => ref.invalidate(labSeriesProvider(key)),
              ),
              data: (s) => s.points.isEmpty
                  ? Center(
                      child: Text(
                        'No results for this test yet',
                        style: AppTypography.body,
                      ),
                    )
                  : _body(context, s),
            ),
          ),
        ],
      ),
    );
  }

  /// The body area this test is linked with (directly first), for this member's body.
  String? _bodyArea(WidgetRef ref) {
    final links =
        ref.watch(labCatalogProvider).valueOrNull?.byId(testId)?.body ?? [];
    final sex = ref.watch(memberProvider(memberId))?.sex;
    final fits = [
      for (final l in links)
        if (l.sex == null || l.sex == sex) l
    ]..sort((a, b) => (a.isDirect ? 0 : 1).compareTo(b.isDirect ? 0 : 1));
    return fits.firstOrNull?.area;
  }

  Widget _body(BuildContext context, LabSeries s) {
    final scheme = Theme.of(context).colorScheme;
    final latest = s.points.last;
    final first = s.points.first;
    final change = latest.value - first.value;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppDimens.spacingL,
        AppDimens.spacingS,
        AppDimens.spacingL,
        32,
      ),
      children: [
        HkCard(
          large: true,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('LATEST RESULT', style: AppTypography.eyebrow),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    LabFormat.value(latest),
                    style: AppTypography.metricLarge.copyWith(
                      color: LabFormat.color(latest.flag, scheme),
                    ),
                  ),
                  LabFlagChip(result: latest),
                ],
              ),
              const SizedBox(height: 8),
              Text(LabFormat.rangeText(latest), style: AppTypography.caption),
              if (latest.rangeSource == 'report' && latest.flagLabel != null)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(latest.flagLabel!, style: AppTypography.caption),
                ),
              if (s.points.length > 1) ...[
                const Divider(height: 24),
                Text(
                  '${change >= 0 ? 'Up' : 'Down'} ${LabFormat.number(change.abs(), s.decimals + 1)} ${s.unit} '
                  'since the first of ${s.points.length} results',
                  style: AppTypography.bodySecondary.copyWith(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (s.points.length > 1) ...[
          HkCard(
            large: true,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Trend over time', style: AppTypography.sectionTitle),
                const SizedBox(height: 2),
                Text(
                  latest.rangeSource == 'report'
                      ? 'Shaded band: range printed on your latest report'
                      : s.guideline != null
                          ? 'Shaded band: guideline cut-offs (${s.guideline!.source})'
                          : 'No reference range to shade — add one from your report',
                  style: AppTypography.caption,
                ),
                LabTrendChart(series: s),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
        if (s.about case final about?) ...[
          LabTestAboutCard(about: about),
          const SizedBox(height: 18),
        ],
        const HkSectionHeader(title: 'All results'),
        const SizedBox(height: 6),
        for (final p in s.points.reversed)
          LabResultTile(
            result: p,
            showDate: true,
            margin: const EdgeInsets.symmetric(vertical: 4),
            onTap: () => context.push(Routes.labReport(p.reportId)),
          ),
        const SizedBox(height: 16),
        HkCard(
          color: AppColors.surfaceMuted,
          showShadow: false,
          padding: const EdgeInsets.all(14),
          child: Text(
            'Reference ranges and guideline bands are for tracking only, not medical advice. '
            'Talk to your doctor about your results.',
            style: AppTypography.caption,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}
