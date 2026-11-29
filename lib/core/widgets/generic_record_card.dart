import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_dimens.dart';
import '../../app/theme/app_typography.dart';
import '../../app/theme/vital_module_colors.dart';
import 'hk_card.dart';

class GenericRecordCard extends StatefulWidget {
  final String title;
  final String? subtitle;
  final DateTime date;
  final IconData icon;
  final String moduleKey;
  final String? categoryTag;
  final int? attachmentCount;
  final VoidCallback? onTap;

  const GenericRecordCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.date,
    required this.icon,
    required this.moduleKey,
    this.categoryTag,
    this.attachmentCount,
    this.onTap,
  });

  @override
  State<GenericRecordCard> createState() => _GenericRecordCardState();
}

class _GenericRecordCardState extends State<GenericRecordCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = VitalModuleColors.getColors(widget.moduleKey);
    final dateFormat = DateFormat('dd MMM yyyy');
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.spacingL,
        vertical: 5,
      ),
      child: AnimatedScale(
        scale: (_pressed && !reduceMotion) ? 0.985 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: HkCard(
          radius: AppDimens.radiusTile,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          onTap: widget.onTap == null
              ? null
              : () {
                  setState(() => _pressed = false);
                  widget.onTap!();
                },
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colors.backgroundColor,
                  borderRadius: BorderRadius.circular(AppDimens.radiusChip),
                ),
                child: Icon(widget.icon, color: colors.iconTint, size: 22),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: AppTypography.cardTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (widget.subtitle != null &&
                        widget.subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        widget.subtitle!,
                        style: AppTypography.bodySecondary,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 5),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          dateFormat.format(widget.date),
                          style: AppTypography.captionSmall,
                        ),
                        if (widget.categoryTag != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: colors.backgroundColor,
                              borderRadius:
                                  BorderRadius.circular(AppDimens.radiusPill),
                            ),
                            child: Text(
                              widget.categoryTag!,
                              style: AppTypography.captionSmall.copyWith(
                                color: colors.iconTint,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        if (widget.attachmentCount != null &&
                            widget.attachmentCount! > 0)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.attach_file_rounded,
                                size: 13,
                                color: AppColors.textMuted,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                '${widget.attachmentCount}',
                                style: AppTypography.captionSmall,
                              ),
                            ],
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textFaint,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
