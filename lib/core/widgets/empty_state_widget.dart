import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_dimens.dart';
import '../../app/theme/app_typography.dart';
import 'hk_card.dart';
import 'hk_primary_button.dart';

/// Shared empty state card across lists and dashboards.
class EmptyStateWidget extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final String? ctaLabel;
  final VoidCallback? onCta;

  const EmptyStateWidget({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.ctaLabel,
    this.onCta,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimens.spacingXL),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: HkCard(
            large: true,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.primarySoftBorder),
                  ),
                  child: Icon(icon, size: 32, color: AppColors.primary),
                ),
                const SizedBox(height: 18),
                Text(
                  title,
                  style: AppTypography.sectionTitle.copyWith(fontSize: 17),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  description,
                  style: AppTypography.body,
                  textAlign: TextAlign.center,
                ),
                if (ctaLabel != null && onCta != null) ...[
                  const SizedBox(height: 22),
                  HkPrimaryButton(
                    label: ctaLabel!,
                    icon: Icons.add_rounded,
                    onPressed: onCta,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
