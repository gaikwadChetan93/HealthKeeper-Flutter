import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/body/anatomy_areas.dart';

/// Buttons over the 3D body: side, zoom, reset, X-ray and layers. Each has a tooltip
/// and a screen-reader label, and gestures are never the only way to do something.
class BodyViewControls extends StatelessWidget {
  final bool xray;
  final VoidCallback onToggleXray;
  final VoidCallback? onLayers;
  final ValueChanged<BodyView> onView;
  final ValueChanged<double> onZoom;
  final VoidCallback onReset;

  const BodyViewControls({
    super.key,
    required this.xray,
    required this.onToggleXray,
    required this.onLayers,
    required this.onView,
    required this.onZoom,
    required this.onReset,
  });

  static const _viewNames = {
    BodyView.front: 'Front',
    BodyView.back: 'Back',
    BodyView.left: 'Their left side',
    BodyView.right: 'Their right side',
  };

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 6,
      runSpacing: 6,
      children: [
        PopupMenuButton<BodyView>(
          tooltip: 'Turn the body',
          onSelected: onView,
          itemBuilder: (_) => [
            for (final e in _viewNames.entries)
              PopupMenuItem(value: e.key, child: Text(e.value)),
          ],
          child: const _Round(icon: Icons.threesixty_rounded),
        ),
        _Button(
          icon: Icons.zoom_in_rounded,
          tooltip: 'Zoom in',
          onTap: () => onZoom(1.4),
        ),
        _Button(
          icon: Icons.zoom_out_rounded,
          tooltip: 'Zoom out',
          onTap: () => onZoom(1 / 1.4),
        ),
        _Button(
          icon: Icons.center_focus_strong_outlined,
          tooltip: 'Reset view',
          onTap: onReset,
        ),
        _Button(
          icon: xray ? Icons.visibility_rounded : Icons.visibility_outlined,
          tooltip: xray ? 'X-ray on: see inside' : 'X-ray off: solid skin',
          selected: xray,
          onTap: onToggleXray,
        ),
        if (onLayers != null)
          _Button(
            icon: Icons.layers_outlined,
            tooltip: 'Layers',
            onTap: onLayers!,
          ),
      ],
    );
  }
}

class _Button extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool selected;

  const _Button({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        toggled: selected ? true : null,
        label: tooltip,
        excludeSemantics: true,
        child: InkResponse(
          onTap: onTap,
          radius: 26,
          child: _Round(icon: icon, selected: selected),
        ),
      ),
    );
  }
}

class _Round extends StatelessWidget {
  final IconData icon;
  final bool selected;

  const _Round({required this.icon, this.selected = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: selected ? AppColors.primary : AppColors.surface,
        shape: BoxShape.circle,
        border:
            Border.all(color: selected ? AppColors.primary : AppColors.border),
        boxShadow: const [
          BoxShadow(
              color: Color(0x14000000), blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      alignment: Alignment.center,
      child: Icon(icon,
          size: 20, color: selected ? AppColors.onPrimary : AppColors.ink),
    );
  }
}

/// A small caption chip, e.g. "Organs" for the current layer.
class BodyChip extends StatelessWidget {
  final String text;
  final Color color;

  const BodyChip({super.key, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppDimens.radiusPill),
      ),
      child: Text(
        text,
        style: AppTypography.captionSmall
            .copyWith(color: color, fontWeight: FontWeight.w700),
      ),
    );
  }
}
