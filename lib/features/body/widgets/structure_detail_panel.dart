import 'package:flutter/material.dart';

import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/body/anatomy_areas.dart';
import '../../../core/body/anatomy_manifest.dart';
import 'body_disclaimer.dart';
import 'organ_detail_panel.dart';

/// A tapped part that no lab test is linked with: its name and what it does.
class StructureDetailPanel extends StatelessWidget {
  final AnatomyStructure structure;
  final VoidCallback onClose;

  const StructureDetailPanel(
      {super.key, required this.structure, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        BodyPanelHeader(title: structure.label, onClose: onClose),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
                AppDimens.spacingL, 4, AppDimens.spacingL, 32),
            children: [
              Text(structure.category, style: AppTypography.eyebrow),
              const SizedBox(height: 6),
              Text(AnatomyAreas.aboutStructure(structure),
                  style: AppTypography.bodySecondary),
              const SizedBox(height: 12),
              Text(
                'No lab tests are linked with this part.',
                style: AppTypography.caption,
              ),
              const SizedBox(height: 16),
              const BodyDisclaimer(),
            ],
          ),
        ),
      ],
    );
  }
}
