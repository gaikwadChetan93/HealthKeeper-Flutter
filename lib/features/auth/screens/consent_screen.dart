import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/auth/auth_controller.dart';
import '../../../core/widgets/hk_card.dart';
import '../../../core/widgets/hk_primary_button.dart';

/// Asked once after first sign-in (and again if the policy changes).
/// Health records can't be saved until health-data processing is allowed.
class ConsentScreen extends ConsumerStatefulWidget {
  const ConsentScreen({super.key});

  @override
  ConsumerState<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends ConsumerState<ConsentScreen> {
  bool _healthData = false;
  bool _terms = false;
  bool _saving = false;
  String? _error;

  Future<void> _continue() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    final auth = ref.read(authProvider.notifier);
    try {
      final current = await auth.consents();
      await auth.saveConsents(current['policy_version'] as String, {
        'health_data_processing': true,
        'terms_of_service': true,
        'privacy_policy': true,
      });
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ready = _healthData && _terms && !_saving;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppDimens.spacingXL),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.primarySoftBorder),
                ),
                child: const Icon(
                  Icons.verified_user_outlined,
                  size: 30,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(height: AppDimens.spacingL),
            Text('Before you start', style: AppTypography.heroTitle),
            const SizedBox(height: 8),
            Text(
              'Please review and confirm how Health Keeper handles your family’s '
              'medical records.',
              style: AppTypography.body,
            ),
            const SizedBox(height: AppDimens.spacingL),
            HkCard(
              color: AppColors.primarySoft,
              borderColor: AppColors.primarySoftBorder,
              showShadow: false,
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.lock_outline_rounded,
                    size: 20,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Health Keeper stores the records you add encrypted on our '
                      'servers in India so you can view them on any device. Your '
                      'data is never sold, and you can export or delete everything anytime.',
                      style: AppTypography.bodySecondary.copyWith(
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimens.spacingL),
            _ConsentCard(
              checked: _healthData,
              title: 'Health record storage & processing',
              description:
                  'I allow Health Keeper to store and process health records for me '
                  'and the family members I add.',
              onChanged: (v) => setState(() => _healthData = v),
            ),
            const SizedBox(height: AppDimens.spacingM),
            _ConsentCard(
              checked: _terms,
              title: 'Terms of Service & Privacy Policy',
              description:
                  'I agree to the Terms of Service and Privacy Policy.',
              onChanged: (v) => setState(() => _terms = v),
            ),
            if (_error != null) ...[
              const SizedBox(height: AppDimens.spacingL),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.errorBg,
                  borderRadius: BorderRadius.circular(AppDimens.radiusTileS),
                  border: Border.all(color: AppColors.errorBorder),
                ),
                child: Text(
                  _error!,
                  style: AppTypography.bodySecondary.copyWith(
                    color: AppColors.error,
                  ),
                ),
              ),
            ],
            const SizedBox(height: AppDimens.spacingXL),
            HkPrimaryButton(
              label: 'Continue',
              loading: _saving,
              onPressed: ready ? _continue : null,
            ),
            const SizedBox(height: AppDimens.spacingS),
            Center(
              child: TextButton(
                onPressed: _saving
                    ? null
                    : () => ref.read(authProvider.notifier).signOut(),
                child: const Text('Not now — sign out'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConsentCard extends StatelessWidget {
  final bool checked;
  final String title;
  final String description;
  final ValueChanged<bool> onChanged;

  const _ConsentCard({
    required this.checked,
    required this.title,
    required this.description,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return HkCard(
      borderColor: checked ? AppColors.primary : AppColors.border,
      color: checked ? AppColors.primarySoft : AppColors.surface,
      showShadow: !checked,
      onTap: () => onChanged(!checked),
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Checkbox(
            value: checked,
            onChanged: (v) => onChanged(v ?? false),
            activeColor: AppColors.primary,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.cardTitle),
                const SizedBox(height: 4),
                Text(description, style: AppTypography.bodySecondary),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
