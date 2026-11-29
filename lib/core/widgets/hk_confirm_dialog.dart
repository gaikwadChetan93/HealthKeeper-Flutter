import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_dimens.dart';
import '../../app/theme/app_typography.dart';
import 'hk_primary_button.dart';

/// Shared confirmation dialog for destructive and important user decisions.
Future<bool> showHkConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'Cancel',
  bool destructive = false,
  IconData? icon,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final accent = destructive ? AppColors.error : AppColors.primary;
      final accentBg = destructive ? AppColors.errorBg : AppColors.primarySoft;

      return AlertDialog(
        scrollable: true,
        contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusCardL),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: accentBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 26, color: accent),
              ),
              const SizedBox(height: 16),
            ],
            Text(
              title,
              style: AppTypography.detailTitle.copyWith(fontSize: 18),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              message,
              style: AppTypography.body,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: HkPrimaryButton(
                    label: cancelLabel,
                    secondary: true,
                    onPressed: () => Navigator.pop(dialogContext, false),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: HkPrimaryButton(
                    label: confirmLabel,
                    destructive: destructive,
                    onPressed: () => Navigator.pop(dialogContext, true),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
  return result == true;
}
