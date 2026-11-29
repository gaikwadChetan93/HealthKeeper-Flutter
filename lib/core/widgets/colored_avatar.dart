import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';

/// Soft-tinted avatar with high-contrast monogram initials matching [HkPersonAvatar].
class ColoredAvatar extends StatelessWidget {
  final String name;
  final double size;
  final int colorIndex;
  final String? imagePath;
  final bool active;

  const ColoredAvatar({
    super.key,
    required this.name,
    this.size = 48,
    this.colorIndex = 0,
    this.imagePath,
    this.active = false,
  });

  String get _initials {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : '?';
  }

  @override
  Widget build(BuildContext context) {
    final hue = AppColors.getAvatarColor(colorIndex);
    final circle = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.tint(hue, 0.14),
        shape: BoxShape.circle,
        border: Border.all(
          color: hue.withValues(alpha: 0.28),
          width: 1,
        ),
      ),
      child: Text(
        _initials,
        style: AppTypography.cardTitle.copyWith(
          fontSize: size * 0.34,
          fontWeight: FontWeight.w800,
          color: hue,
          height: 1,
        ),
      ),
    );

    if (!active) return circle;

    return Container(
      padding: const EdgeInsets.all(2.5),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.primary, width: 2),
      ),
      child: circle,
    );
  }
}
