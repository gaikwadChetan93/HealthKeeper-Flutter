import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_dimens.dart';
import '../../app/theme/app_typography.dart';
import 'hk_card.dart';
import 'hk_primary_button.dart';

/// Shown when data fails to load, with an accessible retry action.
class LoadErrorView extends StatelessWidget {
  final Object error;
  final VoidCallback onRetry;

  const LoadErrorView({super.key, required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.spacingXL),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: HkCard(
            large: true,
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(
                    color: AppColors.errorBg,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.cloud_off_rounded,
                    size: 28,
                    color: AppColors.error,
                  ),
                ),
                const SizedBox(height: AppDimens.spacingL),
                Text(
                  'Unable to load right now',
                  style: AppTypography.sectionTitle,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  '$error',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodySecondary,
                ),
                const SizedBox(height: AppDimens.spacingXL),
                HkPrimaryButton(
                  label: 'Try again',
                  icon: Icons.refresh_rounded,
                  secondary: true,
                  expand: false,
                  onPressed: onRetry,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(text), behavior: SnackBarBehavior.floating),
  );
}
