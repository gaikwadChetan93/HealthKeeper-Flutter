import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_dimens.dart';
import '../../app/theme/app_typography.dart';
import 'colored_avatar.dart';
import 'hk_card.dart';

class PersonCard extends StatelessWidget {
  final String name;
  final String subtitle;
  final String? trailingText;
  final int colorIndex;
  final bool isSelf;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;

  const PersonCard({
    super.key,
    required this.name,
    required this.subtitle,
    this.trailingText,
    this.colorIndex = 0,
    this.isSelf = false,
    this.onTap,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.spacingL,
        vertical: 5,
      ),
      child: HkCard(
        radius: AppDimens.radiusTile,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        onTap: onTap,
        child: Row(
          children: [
            ColoredAvatar(
              name: name,
              colorIndex: colorIndex,
              size: 48,
              active: isSelf,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // The "Primary" badge moves under the name when they don't fit on one
                  // line (large system text).
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        name,
                        style: AppTypography.cardTitle.copyWith(fontSize: 15),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (isSelf) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryContainer,
                            borderRadius:
                                BorderRadius.circular(AppDimens.radiusPill),
                          ),
                          child: Text(
                            'Primary',
                            style: AppTypography.captionSmall.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    trailingText != null
                        ? '$subtitle · $trailingText'
                        : subtitle,
                    style: AppTypography.caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (onEdit != null)
              Semantics(
                button: true,
                label: 'Edit $name',
                child: IconButton(
                  tooltip: 'Edit profile',
                  onPressed: onEdit,
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.surfaceMuted,
                    minimumSize: const Size(44, 44),
                  ),
                  icon: const Icon(
                    Icons.edit_outlined,
                    size: 18,
                    color: AppColors.textMuted5,
                  ),
                ),
              ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textFaint,
            ),
          ],
        ),
      ),
    );
  }
}
