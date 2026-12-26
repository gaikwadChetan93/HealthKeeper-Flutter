import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/route_constants.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/body/body_findings.dart';
import '../../../core/models/lab.dart';
import '../../../core/widgets/hk_card.dart';
import '../../../core/widgets/hk_section_header.dart';
import '../../labs/lab_format.dart';
import '../body_format.dart';

/// Results that aren't tied to one organ (blood counts, sugar, vitamins, tests you
/// named yourself), by panel. Nothing is left out because it has no place on the body.
class GeneralInsightsSection extends StatelessWidget {
  final String memberId;
  final List<GeneralGroup> groups;

  const GeneralInsightsSection(
      {super.key, required this.memberId, required this.groups});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const HkSectionHeader(title: 'Not linked to one body area'),
        const SizedBox(height: 2),
        Text(
          'Blood and whole-body results, and tests you added yourself.',
          style: AppTypography.caption,
        ),
        const SizedBox(height: 8),
        for (final g in groups) ...[
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 4),
            child: Text(g.category.toUpperCase(), style: AppTypography.eyebrow),
          ),
          HkCard(
            showShadow: false,
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < g.tests.length; i++) ...[
                  if (i > 0) const Divider(height: 1),
                  _TestRow(
                    test: g.tests[i],
                    onTap: () => context
                        .push(Routes.labTest(memberId, g.tests[i].testId)),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _TestRow extends StatelessWidget {
  final LabTestSummary test;
  final VoidCallback onTap;

  const _TestRow({required this.test, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final r = test.latest;
    final color = BodyFormat.flagColor(r.flag);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(test.name, style: AppTypography.body),
                  Text(
                    BodyFormat.date(r.takenOn),
                    style: AppTypography.captionSmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  LabFormat.value(r),
                  style: AppTypography.body.copyWith(
                      fontWeight: FontWeight.w700, color: AppColors.ink),
                ),
                Text(
                  BodyFormat.flag(r),
                  style: AppTypography.captionSmall
                      .copyWith(color: color, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
