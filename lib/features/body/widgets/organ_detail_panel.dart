import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/body/anatomy_areas.dart';
import '../../../core/body/body_findings.dart';
import '../../../core/state/lab_providers.dart';
import '../../../core/widgets/hk_section_header.dart';
import '../../../core/widgets/load_error_view.dart';
import '../body_format.dart';
import 'body_disclaimer.dart';
import 'body_finding_card.dart';

/// Below the 3D body when an area is selected: what it does, and every result linked
/// with it, directly or loosely.
class OrganDetailPanel extends ConsumerWidget {
  final String memberId;
  final AnatomyArea area;
  final String sex;
  final AsyncValue<BodyMap> map;
  final DateTime? asOf;
  final VoidCallback onClose;

  const OrganDetailPanel({
    super.key,
    required this.memberId,
    required this.area,
    required this.sex,
    required this.map,
    required this.asOf,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final findings = map.valueOrNull?.area(area.id);
    final name = area.label.toLowerCase();
    return Column(
      children: [
        BodyPanelHeader(title: area.label, onClose: onClose),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
                AppDimens.spacingL, 4, AppDimens.spacingL, 32),
            children: [
              Text(area.about, style: AppTypography.bodySecondary),
              if (asOf != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text('Results up to ${BodyFormat.date(asOf!)}',
                      style: AppTypography.caption
                          .copyWith(color: AppColors.blueAccent)),
                ),
              const SizedBox(height: 14),
              if (!area.inBody(sex))
                Text('This part isn’t in the body model shown.',
                    style: AppTypography.caption)
              else if (map.hasError && findings == null)
                LoadErrorView(
                  error: map.error!,
                  onRetry: () => ref.invalidate(labSummaryAsOfProvider),
                )
              else if (findings == null)
                const Center(child: CircularProgressIndicator())
              else if (findings.isEmpty)
                _NoResults(area: area, sex: sex)
              else ...[
                if (findings.direct.isNotEmpty) ...[
                  HkSectionHeader(title: 'Results linked with the $name'),
                  for (final f in findings.direct) _card(f),
                ],
                if (findings.related.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  const HkSectionHeader(title: 'Related results'),
                  Text(
                    'Linked more loosely, or risk markers. They don’t measure '
                    'the $name itself.',
                    style: AppTypography.caption,
                  ),
                  for (final f in findings.related) _card(f),
                ],
              ],
              const SizedBox(height: 16),
              const BodyDisclaimer(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _card(BodyFinding f) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: BodyFindingCard(memberId: memberId, finding: f, asOf: asOf),
      );
}

/// No results yet: which tests would be linked with this area.
class _NoResults extends ConsumerWidget {
  final AnatomyArea area;
  final String sex;

  const _NoResults({required this.area, required this.sex});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(labCatalogProvider).valueOrNull;
    final names = [
      for (final t in catalog?.tests ?? const [])
        if (t.body.any((l) => l.area == area.id && (l.sex ?? sex) == sex))
          t.name
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('No results linked with the ${area.label.toLowerCase()} yet.',
            style: AppTypography.cardTitle),
        if (names.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text('Tests linked with it: ${names.join(', ')}.',
              style: AppTypography.bodySecondary),
        ],
      ],
    );
  }
}

class BodyPanelHeader extends StatelessWidget {
  final String title;
  final VoidCallback onClose;

  const BodyPanelHeader(
      {super.key, required this.title, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppDimens.spacingL, 10, 4, 0),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title, style: AppTypography.sectionTitle),
            ),
          ),
          IconButton(
            tooltip: 'Close',
            icon: const Icon(Icons.close_rounded),
            onPressed: onClose,
          ),
        ],
      ),
    );
  }
}
