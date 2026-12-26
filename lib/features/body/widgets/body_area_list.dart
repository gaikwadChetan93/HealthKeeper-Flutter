import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/body/body_findings.dart';
import '../../../core/widgets/hk_card.dart';
import '../body_format.dart';

/// Every area of the body, with what is linked with it. This is also how the body is
/// used with a screen reader or without 3D: each row says its state in words.
class BodyAreaList extends StatelessWidget {
  final BodyMap map;
  final ValueChanged<String> onTap;

  const BodyAreaList({super.key, required this.map, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final a in map.sortedAreas)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: _AreaTile(findings: a, onTap: () => onTap(a.area.id)),
          ),
      ],
    );
  }
}

class _AreaTile extends StatelessWidget {
  final AreaFindings findings;
  final VoidCallback onTap;

  const _AreaTile({required this.findings, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final state = findings.state;
    final color = BodyFormat.stateColor(state);
    final summary = BodyFormat.areaSummary(findings);
    return Semantics(
      button: true,
      label: '${findings.area.label}. $summary',
      excludeSemantics: true,
      child: HkCard(
        onTap: onTap,
        showShadow: false,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            _StateDot(state: state, color: color),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(findings.area.label, style: AppTypography.cardTitle),
                  const SizedBox(height: 2),
                  Text(
                    summary,
                    style: AppTypography.caption.copyWith(
                      color: state == AreaState.attention ||
                              state == AreaState.related
                          ? AppColors.bodyAttentionText
                          : null,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textFaint),
          ],
        ),
      ),
    );
  }
}

/// Filled for results outside range on the area itself; a ring for related markers
/// and earlier results, as on the body; grey ring when nothing is linked.
class _StateDot extends StatelessWidget {
  final AreaState state;
  final Color color;

  const _StateDot({required this.state, required this.color});

  @override
  Widget build(BuildContext context) {
    final filled = state == AreaState.attention || state == AreaState.info;
    // No results: a thin, empty ring, so it can't be mistaken for "earlier outside range".
    final none = state == AreaState.none;
    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: filled ? color : Colors.transparent,
        border: Border.all(color: color, width: none ? 1.5 : 3),
      ),
    );
  }
}

/// What the colours mean, shown once results exist.
class BodyLegend extends StatelessWidget {
  const BodyLegend({super.key});

  @override
  Widget build(BuildContext context) {
    Widget item(Color c, bool filled, String text) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: filled ? c : Colors.transparent,
                border: Border.all(color: c, width: 2.5),
              ),
            ),
            const SizedBox(width: 6),
            Flexible(child: Text(text, style: AppTypography.captionSmall)),
          ],
        );
    return Padding(
      padding: const EdgeInsets.only(top: AppDimens.spacingS),
      child: Wrap(
        spacing: 14,
        runSpacing: 6,
        children: [
          item(AppColors.bodyInfo, true, 'Results, none outside range'),
          item(AppColors.bodyAttention, true, 'Outside range'),
          item(AppColors.bodyAttention, false, 'Related marker outside range'),
          item(AppColors.bodyHistory, false, 'Earlier outside range'),
        ],
      ),
    );
  }
}
