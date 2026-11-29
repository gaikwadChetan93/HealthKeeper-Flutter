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
import '../lab_format.dart';

/// Reports uploaded but not yet saved: being read, ready to review, or stuck.
class PendingUploads extends ConsumerWidget {
  final String memberId;
  const PendingUploads({super.key, required this.memberId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items =
        ref.watch(labUploadsProvider(memberId)).valueOrNull ?? const [];
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      children: [for (final u in items) _UploadCard(upload: u)],
    );
  }
}

class _UploadCard extends StatelessWidget {
  final LabUpload upload;
  const _UploadCard({required this.upload});

  @override
  Widget build(BuildContext context) {
    final (Widget lead, String status, Color color, Color bg) =
        switch (upload.status) {
      'processing' => (
          const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2.4),
          ),
          'Reading the report…',
          AppColors.primary,
          AppColors.primarySoft,
        ),
      'ready' => (
          const Icon(Icons.check_circle_rounded, color: AppColors.success),
          'Complete · ${LabFormat.results(upload.resultCount)} ready to review',
          AppColors.success,
          AppColors.successBg,
        ),
      'needs_password' => (
          const Icon(Icons.lock_outline_rounded, color: AppColors.warning),
          'Needs the PDF password to unlock',
          AppColors.warning,
          AppColors.warningBg,
        ),
      _ => (
          const Icon(Icons.error_outline_rounded, color: AppColors.error),
          'Couldn’t read this report',
          AppColors.error,
          AppColors.errorBg,
        ),
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimens.spacingL,
        0,
        AppDimens.spacingL,
        10,
      ),
      child: HkCard(
        color: bg,
        borderColor: color.withValues(alpha: 0.35),
        showShadow: false,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        onTap: () => context.push(
          upload.status == 'ready'
              ? Routes.labUploadReview(upload.id)
              : Routes.labUpload(upload.id),
        ),
        child: Row(
          children: [
            lead,
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    upload.fileName,
                    style: AppTypography.cardTitle.copyWith(fontSize: 13.5),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    status,
                    style: AppTypography.caption.copyWith(
                      color: color,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (upload.status == 'ready')
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(AppDimens.radiusPill),
                ),
                child: Text(
                  'Review',
                  style: AppTypography.captionSmall.copyWith(
                    color: AppColors.onPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              )
            else
              Icon(Icons.chevron_right_rounded, color: color),
          ],
        ),
      ),
    );
  }
}
