import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_shadows.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/hk_card.dart';
import '../../../core/widgets/hk_primary_button.dart';
import '../../../core/widgets/standard_app_header.dart';
import '../../auth/theme/hk_brand_tokens.dart';

class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key});

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  int _selectedTier = 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          StandardAppHeader(
            title: 'Health Keeper Plus',
            onBack: () => context.pop(),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppDimens.spacingXL,
                AppDimens.spacingS,
                AppDimens.spacingXL,
                AppDimens.spacingXXL,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      gradient: AppColors.brandHeaderGradient,
                      borderRadius:
                          BorderRadius.circular(AppDimens.radiusCardL),
                      boxShadow: AppShadows.cardLarge,
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: HkBrandTokens.cyanElectric.withValues(
                              alpha: 0.16,
                            ),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: HkBrandTokens.cyanSoft.withValues(
                                alpha: 0.45,
                              ),
                            ),
                          ),
                          child: const Icon(
                            Icons.workspace_premium_rounded,
                            size: 30,
                            color: HkBrandTokens.cyanSoft,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'More Room for Your Family',
                          style: AppTypography.detailTitle.copyWith(
                            color: AppColors.onPrimary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Designed for growing families managing records, labs, and vitals together.',
                          style: AppTypography.bodySecondary.copyWith(
                            color: HkBrandTokens.textSecondary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  const _FeatureCard(
                    icon: Icons.people_outline_rounded,
                    title: 'Expanded Family Profiles',
                    description:
                        'Add more family members under one shared vault',
                  ),
                  const SizedBox(height: 10),
                  const _FeatureCard(
                    icon: Icons.biotech_outlined,
                    title: 'Lab Report PDF Extraction',
                    description:
                        'Organise multi-test lab reports and track trends',
                  ),
                  const SizedBox(height: 10),
                  const _FeatureCard(
                    icon: Icons.show_chart_rounded,
                    title: 'Long-Term Vital Trends',
                    description:
                        'Follow blood pressure, glucose, weight, and more',
                  ),
                  const SizedBox(height: 22),
                  _PricingTile(
                    title: 'Monthly',
                    price: '\$4.99',
                    period: '/month',
                    isSelected: _selectedTier == 0,
                    onTap: () => setState(() => _selectedTier = 0),
                  ),
                  const SizedBox(height: 10),
                  _PricingTile(
                    title: 'Yearly',
                    price: '\$29.99',
                    period: '/year',
                    badge: 'Save 50%',
                    isSelected: _selectedTier == 1,
                    onTap: () => setState(() => _selectedTier = 1),
                  ),
                  const SizedBox(height: 10),
                  _PricingTile(
                    title: 'Lifetime',
                    price: '\$79.99',
                    period: 'one-time',
                    badge: 'Best Value',
                    isSelected: _selectedTier == 2,
                    onTap: () => setState(() => _selectedTier = 2),
                  ),
                  const SizedBox(height: 22),
                  HkPrimaryButton(
                    label: 'Purchases Coming Soon',
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Google Play Billing is not enabled in this preview build yet.',
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Preview pricing shown. Billing integration launches in a future release.',
                    style: AppTypography.caption,
                    textAlign: TextAlign.center,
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

class _FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return HkCard(
      padding: const EdgeInsets.all(14),
      showShadow: false,
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.primaryContainer,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: AppColors.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.cardTitle),
                const SizedBox(height: 2),
                Text(description, style: AppTypography.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PricingTile extends StatelessWidget {
  final String title;
  final String price;
  final String period;
  final String? badge;
  final bool isSelected;
  final VoidCallback onTap;

  const _PricingTile({
    required this.title,
    required this.price,
    required this.period,
    this.badge,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return HkCard(
      color: isSelected ? AppColors.primarySoft : AppColors.surface,
      borderColor: isSelected ? AppColors.primary : AppColors.border,
      showShadow: isSelected,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      onTap: onTap,
      child: Row(
        children: [
          Icon(
            isSelected
                ? Icons.radio_button_checked_rounded
                : Icons.radio_button_unchecked_rounded,
            color: isSelected ? AppColors.primary : AppColors.textMuted,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(title, style: AppTypography.cardTitle),
                if (badge != null)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.primaryContainer,
                      borderRadius: BorderRadius.circular(AppDimens.radiusPill),
                    ),
                    child: Text(
                      badge!,
                      style: AppTypography.captionSmall.copyWith(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                price,
                style: AppTypography.metricSmall.copyWith(
                  color: isSelected ? AppColors.primaryDark : AppColors.ink,
                ),
              ),
              Text(period, style: AppTypography.captionSmall),
            ],
          ),
        ],
      ),
    );
  }
}
