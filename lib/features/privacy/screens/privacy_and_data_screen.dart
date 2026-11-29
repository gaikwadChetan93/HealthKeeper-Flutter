import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/route_constants.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/hk_card.dart';
import '../../../core/widgets/hk_primary_button.dart';
import '../../../core/widgets/standard_app_header.dart';
import '../../settings/widgets/settings_item.dart';

class PrivacyAndDataScreen extends StatelessWidget {
  const PrivacyAndDataScreen({super.key});

  void _showPolicySheet(
    BuildContext context, {
    required String title,
    required List<String> points,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTypography.detailTitle),
              const SizedBox(height: 12),
              for (final p in points) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 6),
                      child: Icon(
                        Icons.circle,
                        size: 6,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(p, style: AppTypography.body)),
                  ],
                ),
                const SizedBox(height: 8),
              ],
              const SizedBox(height: 14),
              HkPrimaryButton(
                label: 'Close',
                onPressed: () => Navigator.pop(c),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          StandardAppHeader(
            title: 'Privacy & Data',
            onBack: () => context.pop(),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppDimens.spacingL,
                AppDimens.spacingS,
                AppDimens.spacingL,
                32,
              ),
              children: [
                HkCard(
                  color: AppColors.primarySoft,
                  borderColor: AppColors.primarySoftBorder,
                  showShadow: false,
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.verified_user_outlined,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'How your data is handled',
                              style: AppTypography.cardTitle.copyWith(
                                color: AppColors.primaryDark,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Your records are stored encrypted on Health Keeper’s servers so they stay safe if you lose your device. Only your sign-in token is saved in Android’s secure keystore.',
                              style: AppTypography.bodySecondary.copyWith(
                                color: AppColors.ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                HkCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      SettingsItem(
                        icon: Icons.download_outlined,
                        title: 'Export My Data',
                        subtitle:
                            'Review what is included in a portable export',
                        onTap: () => context.push(Routes.dataExport),
                      ),
                      const Divider(height: 1, indent: 68),
                      SettingsItem(
                        icon: Icons.delete_forever_outlined,
                        iconColor: AppColors.error,
                        title: 'Delete Account',
                        subtitle:
                            'Permanently remove your account after a 30-day grace period',
                        onTap: () => context.push(Routes.deleteAccount),
                      ),
                      const Divider(height: 1, indent: 68),
                      SettingsItem(
                        icon: Icons.policy_outlined,
                        iconColor: AppColors.blueAccent,
                        title: 'Privacy Summary',
                        subtitle:
                            'How we protect, process, and never sell your data',
                        onTap: () => _showPolicySheet(
                          context,
                          title: 'Privacy Summary',
                          points: const [
                            'Health records, vitals, and lab reports are encrypted in transit and at rest on Health Keeper servers.',
                            'We never sell your personal or family health information or use it for advertising.',
                            'PDF passwords used to unlock protected lab reports are used once and never stored.',
                            'You can delete individual family members or your entire account at any time.',
                          ],
                        ),
                      ),
                      const Divider(height: 1, indent: 68),
                      SettingsItem(
                        icon: Icons.description_outlined,
                        iconColor: AppColors.textMuted3,
                        title: 'Terms & Consent Overview',
                        subtitle:
                            'Review your account and family data commitments',
                        onTap: () => _showPolicySheet(
                          context,
                          title: 'Terms & Consent Overview',
                          points: const [
                            'Health Keeper helps organise records and track vitals, and does not provide medical diagnosis or advice.',
                            'Family member profiles you add must be 18 or older with their consent to store their records.',
                            'Deleting your account signs out all devices immediately and purges server data after 30 days.',
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
