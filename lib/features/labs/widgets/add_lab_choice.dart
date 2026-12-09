import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/route_constants.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/files/picked_files.dart';
import '../../../core/state/lab_upload_providers.dart';
import '../../../core/widgets/hk_card.dart';
import '../../../core/widgets/load_error_view.dart';

/// "Upload a report" (a PDF or a photo) or "Type in results".
Future<void> showAddLabChoice(
  BuildContext context,
  WidgetRef ref,
  String memberId,
) {
  return showModalBottomSheet<void>(
    context: context,
    // Above the tab bar, and scrolls at large text sizes instead of overflowing.
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (c) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Add Lab Results', style: AppTypography.detailTitle),
            const SizedBox(height: 4),
            Text(
              'Choose how you’d like to add this lab report.',
              style: AppTypography.bodySecondary,
            ),
            const SizedBox(height: 16),
            HkCard(
              padding: const EdgeInsets.all(14),
              showShadow: false,
              onTap: () {
                Navigator.pop(c);
                uploadLabReport(context, ref, memberId);
              },
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.upload_file_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Upload a report',
                          style: AppTypography.cardTitle,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'A PDF or a photo. We extract the values for you to verify before saving',
                          style: AppTypography.caption,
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
            const SizedBox(height: 10),
            HkCard(
              padding: const EdgeInsets.all(14),
              showShadow: false,
              onTap: () {
                Navigator.pop(c);
                context.push(Routes.labAdd(memberId));
              },
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.blueSoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.edit_note_rounded,
                      color: AppColors.blueAccent,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Type in results manually',
                          style: AppTypography.cardTitle,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Enter values from a printed or paper lab report',
                          style: AppTypography.caption,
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
          ],
        ),
      ),
    ),
  );
}

/// Picks a PDF or an image (a photo or scan of the report), sends it, and opens the status screen while the server reads it.
Future<void> uploadLabReport(
  BuildContext context,
  WidgetRef ref,
  String memberId,
) async {
  final file = await FilePicker.pickFile(
    type: FileType.custom,
    allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png', 'webp'],
  );
  if (file == null) return;
  final bytes = await file.readAsBytes();
  // The bytes are in memory now; the picker's copy on the phone isn't needed.
  await clearPickedFiles();
  if (!context.mounted) return;
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => PopScope(
      canPop: false,
      child: AlertDialog(
        scrollable: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusCardM),
        ),
        content: Row(
          children: [
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Uploading report…', style: AppTypography.cardTitle),
                  const SizedBox(height: 2),
                  Text(file.name, style: AppTypography.caption),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
  try {
    final up = await ref
        .read(labUploadActionsProvider)
        .upload(memberId, bytes, file.name);
    if (!context.mounted) return;
    Navigator.of(context, rootNavigator: true).pop();
    context.push(Routes.labUpload(up.id));
  } catch (e) {
    if (!context.mounted) return;
    Navigator.of(context, rootNavigator: true).pop();
    showMessage(context, '$e');
  }
}
