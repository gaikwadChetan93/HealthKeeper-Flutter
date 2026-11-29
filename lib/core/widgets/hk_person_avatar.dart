import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';

/// Circular monogram avatar used across the design system.
class HkPersonAvatar extends StatelessWidget {
  final String initials;
  final Color hue;
  final double size;
  final bool active;

  const HkPersonAvatar({
    super.key,
    required this.initials,
    required this.hue,
    this.size = 46,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    final avatar = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.tint(hue, 0.14),
        shape: BoxShape.circle,
        border: Border.all(color: hue.withValues(alpha: 0.25)),
      ),
      child: Text(
        initials,
        style: AppTypography.cardTitle.copyWith(
          fontWeight: FontWeight.w800,
          fontSize: size * 0.34,
          color: hue,
          height: 1,
        ),
      ),
    );

    if (!active) return avatar;

    return Container(
      padding: const EdgeInsets.all(2.5),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.primary, width: 2),
      ),
      child: avatar,
    );
  }
}
