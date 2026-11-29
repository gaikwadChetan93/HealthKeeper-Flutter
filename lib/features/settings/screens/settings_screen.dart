import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/route_constants.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/auth/auth_controller.dart';
import '../../../core/widgets/colored_avatar.dart';
import '../../../core/widgets/hk_card.dart';
import '../../../core/widgets/hk_confirm_dialog.dart';
import '../../../core/widgets/hk_section_header.dart';
import '../../auth/widgets/brand_shield_emblem.dart';
import '../widgets/settings_item.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(authProvider.select((s) => s.me));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppDimens.spacingL,
            14,
            AppDimens.spacingL,
            32,
          ),
          children: [
            Text('ACCOUNT & PREFERENCES', style: AppTypography.eyebrow),
            const SizedBox(height: 4),
            Text('Settings', style: AppTypography.screenTitle),
            const SizedBox(height: 16),
            if (me != null) ...[
              HkCard(
                large: true,
                padding: const EdgeInsets.all(16),
                onTap: () => context.push(Routes.manageSubscription),
                child: Row(
                  children: [
                    ColoredAvatar(name: me.name, size: 52, active: true),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            me.name,
                            style:
                                AppTypography.cardTitle.copyWith(fontSize: 16),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            me.email,
                            style: AppTypography.caption,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primaryContainer,
                              borderRadius:
                                  BorderRadius.circular(AppDimens.radiusPill),
                            ),
                            child: Text(
                              me.planId == 'free'
                                  ? 'Free Plan'
                                  : '${me.planId[0].toUpperCase()}${me.planId.substring(1)} Plan',
                              style: AppTypography.captionSmall.copyWith(
                                color: AppColors.primaryDark,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.textFaint,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
            const HkSectionHeader(title: 'Care & Family'),
            const SizedBox(height: 8),
            HkCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  SettingsItem(
                    icon: Icons.group_outlined,
                    title: 'Family Members',
                    subtitle: 'Manage the people you look after',
                    onTap: () => context.push(Routes.family),
                  ),
                  const Divider(height: 1, indent: 68),
                  SettingsItem(
                    icon: Icons.medical_services_outlined,
                    iconColor: AppColors.blueAccent,
                    title: 'My Doctors',
                    subtitle: 'Shared care team across the whole family',
                    onTap: () => context.push(Routes.doctors),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const HkSectionHeader(title: 'Privacy & Account'),
            const SizedBox(height: 8),
            HkCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  SettingsItem(
                    icon: Icons.shield_outlined,
                    title: 'Privacy & Data',
                    subtitle: 'Storage details, export, and account deletion',
                    onTap: () => context.push(Routes.privacyAndData),
                  ),
                  const Divider(height: 1, indent: 68),
                  SettingsItem(
                    icon: Icons.workspace_premium_outlined,
                    iconColor: AppColors.hueGlucose,
                    title: 'Subscription & Plan',
                    subtitle: 'View your current plan and member limits',
                    onTap: () => context.push(Routes.manageSubscription),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const HkSectionHeader(title: 'Support & App'),
            const SizedBox(height: 8),
            HkCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  SettingsItem(
                    icon: Icons.card_giftcard_outlined,
                    iconColor: AppColors.hueTemperature,
                    title: 'Invite Friends',
                    subtitle: 'Share Health Keeper with loved ones',
                    onTap: () => context.push(Routes.inviteFriends),
                  ),
                  const Divider(height: 1, indent: 68),
                  SettingsItem(
                    icon: Icons.info_outline_rounded,
                    iconColor: AppColors.textMuted3,
                    title: 'About Health Keeper',
                    subtitle: 'App version, privacy pledge, and licenses',
                    onTap: () => _showAboutDialog(context),
                  ),
                  const Divider(height: 1, indent: 68),
                  SettingsItem(
                    icon: Icons.logout_rounded,
                    iconColor: AppColors.error,
                    title: 'Sign Out',
                    subtitle: 'Your records stay safe on your account',
                    onTap: () => _confirmSignOut(context, ref),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Health Keeper · Your Family’s Health. Always Within Reach.',
              style: AppTypography.caption,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final ok = await showHkConfirmDialog(
      context,
      icon: Icons.logout_rounded,
      title: 'Sign out?',
      message:
          'You can sign in again any time to access your family’s records.',
      confirmLabel: 'Sign Out',
    );
    if (ok) await ref.read(authProvider.notifier).signOut();
  }

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'Health Keeper',
      applicationVersion: '1.0.0',
      applicationLegalese: '© 2026 Health Keeper. All rights reserved.',
      applicationIcon: Container(
        width: 52,
        height: 52,
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: AppColors.navy,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const BrandShieldEmblem(
          size: 40,
          waveformProgress: 1.0,
          compact: true,
        ),
      ),
    );
  }
}
