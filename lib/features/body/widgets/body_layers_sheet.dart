import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/body/body_view_controller.dart';

/// Picks what the 3D body shows: a preset, or each system and organ group.
/// Changes apply as they are made.
Future<void> showBodyLayersSheet(
  BuildContext context, {
  required BodyLayers layers,
  required List<String> organCategories,
  required ValueChanged<BodyLayers> onChanged,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.surface,
    builder: (_) => _LayersSheet(
      initial: layers,
      organCategories: organCategories,
      onChanged: onChanged,
    ),
  );
}

class _LayersSheet extends StatefulWidget {
  final BodyLayers initial;
  final List<String> organCategories;
  final ValueChanged<BodyLayers> onChanged;

  const _LayersSheet({
    required this.initial,
    required this.organCategories,
    required this.onChanged,
  });

  @override
  State<_LayersSheet> createState() => _LayersSheetState();
}

class _LayersSheetState extends State<_LayersSheet> {
  late BodyLayers _layers = widget.initial;

  void _set(BodyLayers l) {
    setState(() => _layers = l);
    widget.onChanged(l);
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      maxChildSize: 0.92,
      builder: (context, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(
            AppDimens.spacingL, 0, AppDimens.spacingL, 24),
        children: [
          Text('Layers', style: AppTypography.sectionTitle),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final e in BodyLayers.presets.entries)
                ChoiceChip(
                  label: Text(e.key),
                  selected: _layers == e.value,
                  onSelected: (_) => _set(e.value),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text('SYSTEMS', style: AppTypography.eyebrow),
          for (final e in BodyLayers.systemNames.entries)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(e.value, style: AppTypography.body),
              value: _layers.systems.contains(e.key),
              onChanged: (on) => _set(_layers.withSystem(e.key, on)),
            ),
          if (_layers.systems.contains('organs')) ...[
            const SizedBox(height: 8),
            Text('ORGAN GROUPS', style: AppTypography.eyebrow),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in widget.organCategories)
                  FilterChip(
                    label: Text(c),
                    selected: _layers.showsOrganCategory(c),
                    onSelected: (on) => _set(_layers.withOrganCategory(
                        c, on, widget.organCategories)),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Text(
            'A selected body area is always shown, even when its layer is off.',
            style: AppTypography.caption,
          ),
        ],
      ),
    );
  }
}
