import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/route_constants.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/models/lab_upload.dart';
import '../../../core/state/lab_upload_providers.dart';
import '../../../core/widgets/hk_card.dart';
import '../../../core/widgets/hk_primary_button.dart';
import '../../../core/widgets/load_error_view.dart';
import '../../../core/widgets/standard_app_header.dart';
import '../widgets/upload_password_form.dart';
import '../lab_format.dart';

/// Shows a report being read: processing, then complete (or what went wrong).
class UploadStatusScreen extends ConsumerWidget {
  final String uploadId;

  const UploadStatusScreen({super.key, required this.uploadId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final upload = ref.watch(labUploadProvider(uploadId));
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          StandardAppHeader(
              title: 'Lab Report Upload', onBack: () => context.pop()),
          Expanded(
            child: upload.when(
              skipLoadingOnRefresh: true,
              loading: () => const _Processing(),
              error: (e, _) => LoadErrorView(
                error: e,
                onRetry: () => ref.invalidate(labUploadProvider(uploadId)),
              ),
              data: (up) => SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: switch (up.status) {
                  'processing' => const _Processing(),
                  'ready' => _Complete(upload: up),
                  'needs_password' => UploadPasswordForm(upload: up),
                  'saved' => _Saved(upload: up),
                  _ => _Failed(upload: up),
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Processing extends StatelessWidget {
  const _Processing();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: HkCard(
        large: true,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 68,
              height: 68,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: const SizedBox(
                width: 34,
                height: 34,
                child: CircularProgressIndicator(strokeWidth: 3.5),
              ),
            ),
            const SizedBox(height: 20),
            Text('Reading your report…', style: AppTypography.detailTitle),
            const SizedBox(height: 10),
            Text(
              'Extracting each test, its value, and the reference range printed by the lab. '
              'This usually takes a few seconds.\n\n'
              'You can leave this screen — the upload stays in Lab Results until you review and save it.',
              textAlign: TextAlign.center,
              style: AppTypography.body,
            ),
          ],
        ),
      ),
    );
  }
}

class _Complete extends StatelessWidget {
  final LabUpload upload;
  const _Complete({required this.upload});

  @override
  Widget build(BuildContext context) {
    final ex = upload.extracted!;
    final review = ex.results.where((r) => r.needsReview).length;
    return Center(
      child: HkCard(
        large: true,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: const BoxDecoration(
                color: AppColors.successBg,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                size: 38,
                color: AppColors.success,
              ),
            ),
            const SizedBox(height: 18),
            Text('Extraction Complete', style: AppTypography.detailTitle),
            const SizedBox(height: 8),
            Text(
              ex.results.isEmpty
                  ? 'We couldn’t find test results we recognise in this report. You can add them manually.'
                  : 'Found ${LabFormat.results(ex.results.length)}${review > 0 ? ', with $review marked to double-check' : ''}. '
                      'Review the values against your report before saving.',
              textAlign: TextAlign.center,
              style: AppTypography.body,
            ),
            const SizedBox(height: 24),
            HkPrimaryButton(
              label: 'Review Results',
              icon: Icons.fact_check_outlined,
              onPressed: () =>
                  context.pushReplacement(Routes.labUploadReview(upload.id)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Saved extends StatelessWidget {
  final LabUpload upload;
  const _Saved({required this.upload});

  @override
  Widget build(BuildContext context) => Center(
        child: HkCard(
          large: true,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle_rounded,
                size: 48,
                color: AppColors.success,
              ),
              const SizedBox(height: 14),
              Text('Report already saved', style: AppTypography.detailTitle),
              const SizedBox(height: 18),
              HkPrimaryButton(
                label: 'Open Saved Report',
                onPressed: () =>
                    context.pushReplacement(Routes.labReport(upload.reportId!)),
              ),
            ],
          ),
        ),
      );
}

class _Failed extends ConsumerWidget {
  final LabUpload upload;
  const _Failed({required this.upload});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Center(
      child: HkCard(
        large: true,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: AppColors.errorBg,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.error_outline_rounded,
                size: 34,
                color: AppColors.error,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Couldn’t read this report',
              style: AppTypography.detailTitle,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              upload.errorMessage ?? 'Something went wrong reading the PDF.',
              textAlign: TextAlign.center,
              style: AppTypography.body,
            ),
            const SizedBox(height: 22),
            HkPrimaryButton(
              label: 'Type in results instead',
              onPressed: () =>
                  context.pushReplacement(Routes.labAdd(upload.memberId)),
            ),
            const SizedBox(height: AppDimens.spacingS),
            TextButton(
              onPressed: () async {
                await ref.read(labUploadActionsProvider).discard(upload);
                if (context.mounted) context.pop();
              },
              child: const Text('Remove this upload'),
            ),
          ],
        ),
      ),
    );
  }
}
