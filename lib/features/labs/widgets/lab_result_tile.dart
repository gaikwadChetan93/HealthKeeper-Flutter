import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/models/lab.dart';
import '../../../core/widgets/hk_card.dart';
import '../lab_format.dart';
import 'lab_flag_chip.dart';

/// One lab result card: test name, value, non-color-only flag, and range provenance.
class LabResultTile extends StatelessWidget {
  final LabResultItem result;
  final VoidCallback? onTap;
  final bool showDate;
  final String? trailingNote;
  final VoidCallback? onEdit;
  final EdgeInsetsGeometry margin;

  const LabResultTile({
    super.key,
    required this.result,
    this.onTap,
    this.showDate = false,
    this.trailingNote,
    this.onEdit,
    this.margin = const EdgeInsets.symmetric(
      horizontal: AppDimens.spacingL,
      vertical: 4,
    ),
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final valueColor = LabFormat.color(result.flag, scheme);

    return Padding(
      padding: margin,
      child: HkCard(
        radius: AppDimens.radiusTile,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        onTap: onTap,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    result.name,
                    style: AppTypography.cardTitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    showDate
                        ? DateFormat('d MMM yyyy').format(result.takenOn)
                        : LabFormat.rangeText(result),
                    style: AppTypography.caption,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (trailingNote != null) ...[
                    const SizedBox(height: 2),
                    Text(trailingNote!, style: AppTypography.captionSmall),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppDimens.spacingS),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  LabFormat.value(result),
                  style: AppTypography.metricSmall.copyWith(color: valueColor),
                ),
                const SizedBox(height: 5),
                LabFlagChip(result: result),
              ],
            ),
            if (onEdit != null)
              IconButton(
                tooltip: 'Edit result',
                style: IconButton.styleFrom(
                  minimumSize: const Size(44, 44),
                ),
                icon: const Icon(
                  Icons.edit_outlined,
                  size: 19,
                  color: AppColors.textMuted3,
                ),
                onPressed: onEdit,
              )
            else if (onTap != null) ...[
              const SizedBox(width: 4),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textFaint,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
