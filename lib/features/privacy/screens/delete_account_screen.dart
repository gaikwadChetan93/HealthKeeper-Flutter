import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/auth/auth_controller.dart';
import '../../../core/widgets/hk_card.dart';
import '../../../core/widgets/hk_primary_button.dart';
import '../../../core/widgets/standard_app_header.dart';

/// Deletes the whole account. Every device is signed out at once; the data is
/// removed from the servers after 30 days, and signing in before then offers
/// to restore it.
class DeleteAccountScreen extends ConsumerStatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  ConsumerState<DeleteAccountScreen> createState() =>
      _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends ConsumerState<DeleteAccountScreen> {
  String _typed = '';
  bool _deleting = false;
  String? _error;

  static const _deleted = [
    'Your account and sign-in',
    'Your profile and every family member',
    'All health records and vitals',
    'Lab reports and uploaded report files',
    'Your saved doctors',
    'Your consent choices',
  ];

  Future<void> _delete() async {
    setState(() {
      _deleting = true;
      _error = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    try {
      final purgeAfter = await ref.read(authProvider.notifier).deleteAccount();
      messenger.showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 8),
          content: Text(
            'Your account is scheduled for deletion. Everything will be removed for good on '
            '${DateFormat('d MMMM yyyy').format(purgeAfter)}. Sign in before then to restore it.',
          ),
        ),
      );
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ready = _typed.trim() == 'DELETE' && !_deleting;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          StandardAppHeader(
            title: 'Delete Account',
            onBack: () => context.pop(),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppDimens.spacingXL),
              children: [
                Center(
                  child: Container(
                    width: 68,
                    height: 68,
                    decoration: const BoxDecoration(
                      color: AppColors.errorBg,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.warning_amber_rounded,
                      size: 36,
                      color: AppColors.error,
                    ),
                  ),
                ),
                const SizedBox(height: AppDimens.spacingL),
                Text(
                  'Delete your account?',
                  textAlign: TextAlign.center,
                  style: AppTypography.detailTitle,
                ),
                const SizedBox(height: 8),
                Text(
                  'You’ll be signed out on every device straight away. Everything is removed '
                  'from our servers after 30 days. Until then you can restore your account by '
                  'signing in again.',
                  textAlign: TextAlign.center,
                  style: AppTypography.body,
                ),
                const SizedBox(height: AppDimens.spacingL),
                HkCard(
                  color: AppColors.errorBg,
                  borderColor: AppColors.errorBorder,
                  showShadow: false,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'WHAT WILL BE DELETED',
                        style: AppTypography.eyebrow.copyWith(
                          color: AppColors.error,
                        ),
                      ),
                      const SizedBox(height: 10),
                      for (final item in _deleted)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 7),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.close_rounded,
                                size: 17,
                                color: AppColors.error,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  item,
                                  style: AppTypography.bodySecondary.copyWith(
                                    color: AppColors.ink,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppDimens.spacingM),
                Text(
                  'Only want to remove one family member? Open Family Members and choose Delete on their profile.',
                  style: AppTypography.caption,
                ),
                const SizedBox(height: AppDimens.spacingL),
                TextField(
                  enabled: !_deleting,
                  autocorrect: false,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: 'Type DELETE to confirm',
                  ),
                  onChanged: (v) => setState(() => _typed = v),
                ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppDimens.spacingM),
                    child: Text(
                      _error!,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                  ),
                const SizedBox(height: AppDimens.spacingXL),
                HkPrimaryButton(
                  label: 'Delete My Account',
                  destructive: true,
                  loading: _deleting,
                  onPressed: ready ? _delete : null,
                ),
                const SizedBox(height: AppDimens.spacingM),
                HkPrimaryButton(
                  label: 'Cancel',
                  secondary: true,
                  onPressed: _deleting ? null : () => context.pop(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
