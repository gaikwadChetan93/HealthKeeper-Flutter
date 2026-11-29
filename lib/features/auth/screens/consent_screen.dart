import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/auth/auth_controller.dart';
import '../../../core/models/privacy_notice.dart';
import '../../../core/state/privacy_providers.dart';
import '../../../core/widgets/hk_card.dart';
import '../../../core/widgets/hk_primary_button.dart';
import '../../../core/widgets/load_error_view.dart';
import '../../privacy/widgets/privacy_notice_view.dart';

/// Asked after first sign-in, and again whenever the privacy notice changes.
/// Health records can't be kept without explicit consent to health data processing;
/// usage statistics are a separate, optional choice that starts off.
class ConsentScreen extends ConsumerStatefulWidget {
  const ConsentScreen({super.key});

  @override
  ConsumerState<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends ConsumerState<ConsentScreen> {
  bool _healthData = false;
  bool _terms = false;
  bool? _analytics; // null until read from what they chose before
  bool _saving = false;
  String? _error;

  Future<void> _continue(PrivacyNotice notice) async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(authProvider.notifier).saveConsents(notice.policyVersion, {
        ConsentPurpose.healthData: true,
        ConsentPurpose.terms: true,
        ConsentPurpose.privacy: true,
        ConsentPurpose.analytics: _analytics ?? false,
      });
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final notice = ref.watch(privacyNoticeProvider);
    final updating = ref.watch(authProvider).me?.consentUpdateRequired ?? false;
    // Keep an earlier choice about usage statistics when asking again.
    _analytics ??=
        ref.watch(consentsProvider).valueOrNull?[ConsentPurpose.analytics];
    final ready = _healthData && _terms && !_saving;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: notice.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => LoadErrorView(
            error: e,
            onRetry: () => ref.invalidate(privacyNoticeProvider),
          ),
          data: (n) => ListView(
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
              Text(
                updating
                    ? 'We’ve updated our privacy notice'
                    : 'Before you start',
                style: AppTypography.heroTitle,
              ),
              const SizedBox(height: 8),
              Text(
                updating
                    ? 'Please read it and agree again to keep using the app.'
                    : 'Please review and confirm how Health Keeper handles your family’s '
                        'medical records.',
                style: AppTypography.body,
              ),
              const SizedBox(height: AppDimens.spacingL),
              HkCard(
                showShadow: false,
                padding: const EdgeInsets.all(16),
                child: PrivacyNoticeView(notice: n),
              ),
              const SizedBox(height: AppDimens.spacingL),
              _ConsentCard(
                checked: _healthData,
                title: 'Health record storage & processing',
                description:
                    'I consent to Health Keeper storing and processing health records '
                    'for me and the family members I add, as described above.',
                onChanged: (v) => setState(() => _healthData = v),
              ),
              const SizedBox(height: AppDimens.spacingM),
              _ConsentCard(
                checked: _terms,
                title: 'Terms of Service & Privacy Policy',
                description:
                    'I’m 18 or older and agree to the Terms of Service and Privacy Policy.',
                onChanged: (v) => setState(() => _terms = v),
              ),
              const SizedBox(height: AppDimens.spacingM),
              HkCard(
                showShadow: false,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: SwitchListTile(
                  value: _analytics ?? false,
                  onChanged: (v) => setState(() => _analytics = v),
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: AppColors.onPrimary,
                  activeTrackColor: AppColors.primary,
                  title: Text(
                    'Share usage statistics (optional)',
                    style: AppTypography.cardTitle,
                  ),
                  subtitle: Text(
                    'Helps us find problems. Never includes health data. You can change this in Settings.',
                    style: AppTypography.bodySecondary,
                  ),
                ),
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
                label: 'Agree and continue',
                loading: _saving,
                onPressed: ready ? () => _continue(n) : null,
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
