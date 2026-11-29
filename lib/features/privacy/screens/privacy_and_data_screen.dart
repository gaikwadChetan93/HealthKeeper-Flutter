import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/route_constants.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/state/privacy_providers.dart';
import '../../../core/widgets/hk_card.dart';
import '../../../core/widgets/standard_app_header.dart';
import '../../settings/widgets/settings_item.dart';
import '../widgets/app_lock_tile.dart';

class PrivacyAndDataScreen extends ConsumerWidget {
  const PrivacyAndDataScreen({super.key});

  /// Opens a policy once the notice (which holds the links) has loaded.
  void _open(BuildContext context, WidgetRef ref, String key) {
    final notice = ref.read(privacyNoticeProvider).valueOrNull;
    if (notice != null) openPolicy(context, notice, key);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(privacyNoticeProvider); // loads the policy links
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
                        icon: Icons.tune_outlined,
                        title: 'Your Choices',
                        subtitle:
                            'What you’ve agreed to, and the privacy notice',
                        onTap: () => context.push(Routes.privacyChoices),
                      ),
                      const Divider(height: 1, indent: 68),
                      const AppLockTile(),
                      const Divider(height: 1, indent: 68),
                      SettingsItem(
                        icon: Icons.support_agent_outlined,
                        iconColor: AppColors.blueAccent,
                        title: 'Contact Us About Privacy',
                        subtitle: 'Questions, corrections and complaints',
                        onTap: () => context.push(Routes.privacyContact),
                      ),
                      const Divider(height: 1, indent: 68),
                      SettingsItem(
                        icon: Icons.person_pin_outlined,
                        title: 'Nominee',
                        subtitle: 'Someone to act for you if you can’t',
                        onTap: () => context.push(Routes.nominee),
                      ),
                      const Divider(height: 1, indent: 68),
                      SettingsItem(
                        icon: Icons.download_outlined,
                        title: 'Export My Data',
                        subtitle:
                            'Download a copy of everything, to keep or move',
                        onTap: () => context.push(Routes.dataExport),
                      ),
                      const Divider(height: 1, indent: 68),
                      SettingsItem(
                        icon: Icons.delete_forever_outlined,
                        iconColor: AppColors.error,
                        title: 'Delete Account',
                        subtitle:
                            'Remove your account, with 30 days to change your mind or right away',
                        onTap: () => context.push(Routes.deleteAccount),
                      ),
                      const Divider(height: 1, indent: 68),
                      SettingsItem(
                        icon: Icons.policy_outlined,
                        iconColor: AppColors.blueAccent,
                        title: 'Privacy Policy',
                        subtitle: 'Read our privacy policy',
                        onTap: () => _open(context, ref, 'privacy'),
                      ),
                      const Divider(height: 1, indent: 68),
                      SettingsItem(
                        icon: Icons.description_outlined,
                        iconColor: AppColors.textMuted3,
                        title: 'Terms & Conditions',
                        subtitle: 'Read our terms of service',
                        onTap: () => _open(context, ref, 'terms'),
                      ),
                      const Divider(height: 1, indent: 68),
                      SettingsItem(
                        icon: Icons.health_and_safety_outlined,
                        iconColor: AppColors.primary,
                        title: 'Health Data Policy',
                        subtitle: 'How we handle consumer health data (US)',
                        onTap: () => _open(context, ref, 'health-data'),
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
