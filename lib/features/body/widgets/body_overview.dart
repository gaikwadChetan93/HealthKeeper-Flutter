import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/body/body_findings.dart';
import '../../../core/models/member.dart';
import '../../../core/state/body_providers.dart';
import '../../../core/state/lab_providers.dart';
import '../../../core/state/lab_upload_providers.dart';
import '../../../core/widgets/hk_card.dart';
import '../../../core/widgets/hk_section_header.dart';
import '../../../core/widgets/load_error_view.dart';
import '../../labs/widgets/add_lab_choice.dart';
import '../../labs/widgets/pending_uploads.dart';
import '../body_format.dart';
import 'body_area_list.dart';
import 'body_disclaimer.dart';
import 'body_timeline.dart';
import 'general_insights_section.dart';

/// Below the 3D body when nothing is selected: where things stand, the body areas,
/// results not shown on the body, report dates, and the disclaimer.
class BodyOverview extends ConsumerWidget {
  final String memberId;
  final Member? member;
  final String sex;
  final AsyncValue<BodyMap> map;
  final DateTime? asOf;
  final ValueChanged<DateTime?> onAsOf;
  final ValueChanged<String> onArea;

  const BodyOverview({
    super.key,
    required this.memberId,
    required this.member,
    required this.sex,
    required this.map,
    required this.asOf,
    required this.onAsOf,
    required this.onArea,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending =
        ref.watch(labUploadsProvider(memberId)).valueOrNull?.length ?? 0;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
          AppDimens.spacingL, 12, AppDimens.spacingL, 32),
      children: [
        if (asOf != null)
          _AsOfBanner(asOf: asOf!, onLatest: () => onAsOf(null)),
        if (canPickBody(member)) _BodyPicker(memberId: memberId, sex: sex),
        ...map.when(
          loading: () => const [
            Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            ),
          ],
          error: (e, _) => [
            LoadErrorView(
              error: e,
              onRetry: () {
                ref.invalidate(labSummaryAsOfProvider);
                ref.invalidate(labCatalogProvider);
              },
            ),
          ],
          data: (m) => [
            _StatusCard(map: m, memberId: memberId, asOf: asOf),
            if (pending > 0 && asOf == null) ...[
              const SizedBox(height: 10),
              Text(
                'Waiting for your review, not on the body yet:',
                style: AppTypography.caption,
              ),
              const SizedBox(height: 6),
              PendingUploads(memberId: memberId),
            ],
            if (m.hasResults) const BodyLegend(),
            const SizedBox(height: 18),
            HkSectionHeader(
                title: m.hasResults ? 'Body areas' : 'Explore the body'),
            const SizedBox(height: 6),
            BodyAreaList(map: m, onTap: onArea),
            if (m.general.isNotEmpty) ...[
              const SizedBox(height: 18),
              GeneralInsightsSection(memberId: memberId, groups: m.general),
            ],
            const SizedBox(height: 18),
            BodyTimeline(memberId: memberId, asOf: asOf, onPick: onAsOf),
          ],
        ),
        const SizedBox(height: 18),
        const BodyDisclaimer(),
      ],
    );
  }
}

class _StatusCard extends ConsumerWidget {
  final BodyMap map;
  final String memberId;
  final DateTime? asOf;

  const _StatusCard(
      {required this.map, required this.memberId, required this.asOf});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!map.hasResults) {
      return HkCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(asOf == null ? 'No lab results yet' : 'No results by then',
                style: AppTypography.cardTitle),
            const SizedBox(height: 4),
            Text(
              'Tap any part of the body, or an area below, to learn what it '
              'does. Lab results you add will be linked with the body areas '
              'they relate to.',
              style: AppTypography.bodySecondary,
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => showAddLabChoice(context, ref, memberId),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add lab results'),
            ),
          ],
        ),
      );
    }
    final outside = map.outsideCount;
    return HkCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            outside == 0
                ? 'None of the latest results is outside its range'
                : '$outside of ${map.testCount} tests outside their range',
            style: AppTypography.cardTitle.copyWith(
                color:
                    outside == 0 ? AppColors.ink : AppColors.bodyAttentionText),
          ),
          const SizedBox(height: 4),
          Text(
            '${map.testCount} tests · latest result '
            '${BodyFormat.date(map.latestDate!)}. '
            '${map.noRangeCount == 0 ? '' : '${map.noRangeCount} with no range to compare. '}'
            'Each result is compared with the range on its report, or a '
            'guideline when the report had none.',
            style: AppTypography.bodySecondary,
          ),
        ],
      ),
    );
  }
}

class _AsOfBanner extends StatelessWidget {
  final DateTime asOf;
  final VoidCallback onLatest;

  const _AsOfBanner({required this.asOf, required this.onLatest});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: HkCard(
        color: AppColors.blueSoft,
        showShadow: false,
        padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
        child: Row(
          children: [
            const Icon(Icons.history_rounded, color: AppColors.blueAccent),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Showing results up to ${BodyFormat.date(asOf)}',
                style: AppTypography.body,
              ),
            ),
            TextButton(onPressed: onLatest, child: const Text('Latest')),
          ],
        ),
      ),
    );
  }
}

class _BodyPicker extends ConsumerWidget {
  final String memberId;
  final String sex;

  const _BodyPicker({required this.memberId, required this.sex});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Body model', style: AppTypography.caption),
          const SizedBox(height: 6),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'female', label: Text('Female')),
              ButtonSegment(value: 'male', label: Text('Male')),
            ],
            selected: {sex},
            showSelectedIcon: false,
            onSelectionChanged: (v) => ref
                .read(bodySexChoiceProvider(memberId).notifier)
                .state = v.first,
          ),
        ],
      ),
    );
  }
}
