import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/route_constants.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/auth/auth_controller.dart';
import '../../../core/widgets/hk_card.dart';
import '../../../core/widgets/hk_primary_button.dart';
import '../../../core/widgets/standard_app_header.dart';

class ManageSubscriptionScreen extends ConsumerWidget {
  const ManageSubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(authProvider.select((s) => s.me));
    final planId = me?.planId ?? 'free';
    final planLabel = planId == 'free'
        ? 'Free Plan'
        : '${planId[0].toUpperCase()}${planId.substring(1)} Plan';
    final memberLimit = me?.maxFamilyMembers;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          StandardAppHeader(
            title: 'Subscription',
            onBack: () => context.pop(),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppDimens.spacingXL),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  HkCard(
                    large: true,
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: const BoxDecoration(
                            color: AppColors.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.workspace_premium_outlined,
                            size: 32,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(planLabel, style: AppTypography.detailTitle),
                        const SizedBox(height: 6),
                        Text(
                          planId == 'free'
                              ? 'Your current plan includes core family record and vitals tracking.'
                              : 'Your subscription is active on this account.',
                          style: AppTypography.bodySecondary,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDimens.spacingL),
                  HkCard(
                    large: true,
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('WHAT’S INCLUDED', style: AppTypography.eyebrow),
                        const SizedBox(height: 12),
                        _PlanFeature(
                          label: memberLimit != null
                              ? 'Up to $memberLimit family member profile${memberLimit == 1 ? '' : 's'}'
                              : 'Family member profiles',
                        ),
                        const SizedBox(height: 10),
                        const _PlanFeature(
                          label: '20 health record & vitals tracking modules',
                        ),
                        const SizedBox(height: 10),
                        const _PlanFeature(
                          label:
                              'Encrypted storage across your signed-in devices',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDimens.spacingXL),
                  HkPrimaryButton(
                    label: 'See Upgrade Plans',
                    icon: Icons.arrow_forward_rounded,
                    onPressed: () => context.push(Routes.paywall),
                  ),
                  const SizedBox(height: AppDimens.spacingS),
                  Center(
                    child: TextButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'In-app billing restore will be available when plans launch.',
                            ),
                          ),
                        );
                      },
                      child: const Text('Restore Purchases'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanFeature extends StatelessWidget {
  final String label;

  const _PlanFeature({required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(
          Icons.check_circle_outline_rounded,
          size: 20,
          color: AppColors.primary,
        ),
        const SizedBox(width: AppDimens.spacingM),
        Expanded(child: Text(label, style: AppTypography.body)),
      ],
    );
  }
}
