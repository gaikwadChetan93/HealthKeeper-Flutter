import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_dimens.dart';
import '../../app/theme/app_shadows.dart';
import '../../app/theme/app_typography.dart';

/// Shared primary, secondary, and destructive CTA button.
///
/// Guarantees a minimum 50dp touch height, subtle press feedback that respects
/// reduced-motion settings, and clear loading states.
class HkPrimaryButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool secondary;
  final bool destructive;
  final bool loading;
  final bool expand;
  final IconData? icon;

  const HkPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.secondary = false,
    this.destructive = false,
    this.loading = false,
    this.expand = true,
    this.icon,
  });

  @override
  State<HkPrimaryButton> createState() => _HkPrimaryButtonState();
}

class _HkPrimaryButtonState extends State<HkPrimaryButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final disabled = widget.onPressed == null || widget.loading;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    final Color bg;
    final Color fg;
    final Border? border;
    final List<BoxShadow>? shadow;

    if (widget.destructive) {
      bg = AppColors.errorBg;
      fg = AppColors.error;
      border = Border.all(color: AppColors.errorBorder);
      shadow = null;
    } else if (widget.secondary) {
      bg = AppColors.surface;
      fg = AppColors.ink;
      border = Border.all(color: AppColors.border);
      shadow = AppShadows.subtle;
    } else {
      bg = AppColors.primary;
      fg = AppColors.onPrimary;
      border = null;
      shadow = disabled ? null : AppShadows.primaryGlow;
    }

    final child = Row(
      mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.loading) ...[
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2.2, color: fg),
          ),
          const SizedBox(width: 10),
        ] else if (widget.icon != null) ...[
          Icon(widget.icon, size: 19, color: fg),
          const SizedBox(width: 8),
        ],
        // Long labels wrap onto a second line at large text sizes rather than
        // being cut off ("Share Link Comin…").
        Flexible(
          child: Text(
            widget.label,
            style: AppTypography.button.copyWith(color: fg),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );

    return Semantics(
      button: true,
      enabled: !disabled,
      label: widget.label,
      child: AnimatedScale(
        scale: (_pressed && !disabled && !reduceMotion) ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: Opacity(
          opacity: disabled && widget.onPressed == null ? 0.52 : 1.0,
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(AppDimens.radiusTileS),
            child: InkWell(
              onTap: disabled ? null : widget.onPressed,
              onHighlightChanged: (v) {
                if (mounted) setState(() => _pressed = v);
              },
              borderRadius: BorderRadius.circular(AppDimens.radiusTileS),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 50),
                child: Container(
                  width: widget.expand ? double.infinity : null,
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 20,
                  ),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(AppDimens.radiusTileS),
                    border: border,
                    boxShadow: shadow,
                  ),
                  alignment: Alignment.center,
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
