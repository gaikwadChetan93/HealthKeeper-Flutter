import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/route_constants.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/models/lab_upload.dart';
import '../../../core/widgets/hk_card.dart';
import 'suggest_test_dialog.dart';

/// Warnings before saving: someone else's report, or one already saved.
class ReviewNotices extends StatelessWidget {
  final UploadExtracted extracted;
  final String? memberName;
  final String fileName;

  const ReviewNotices({
    super.key,
    required this.extracted,
    required this.memberName,
    required this.fileName,
  });

  @override
  Widget build(BuildContext context) {
    final review = extracted.results.where((r) => r.needsReview).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(fileName, style: AppTypography.caption),
        const SizedBox(height: 4),
        Text(
          'We read ${extracted.results.length} results. Check each value against the report'
          '${review > 0 ? ' — $review are marked to double-check' : ''}. Untick anything that’s wrong.',
          style: AppTypography.body,
        ),
        if (extracted.nameMismatch)
          _Banner(
            icon: Icons.person_search_outlined,
            text:
                'The name on this report doesn’t look like ${memberName ?? 'this family member'}. '
                'Make sure you’re saving it for the right person.',
          ),
        if (extracted.duplicateOfReportId != null)
          _Banner(
            icon: Icons.content_copy_outlined,
            text: 'You’ve saved this report before.',
            action: TextButton(
              onPressed: () => context.push(
                Routes.labReport(extracted.duplicateOfReportId!),
              ),
              child: const Text('Open it'),
            ),
          ),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _Banner extends StatelessWidget {
  final IconData icon;
  final String text;
  final Widget? action;

  const _Banner({required this.icon, required this.text, this.action});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: HkCard(
        color: AppColors.warningBg,
        borderColor: AppColors.warningBorder,
        showShadow: false,
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(icon, color: AppColors.warning),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: AppTypography.bodySecondary.copyWith(
                  color: AppColors.warning,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (action != null) action!,
          ],
        ),
      ),
    );
  }
}

/// Lines that looked like results but whose test we don't know, so nothing is guessed.
class UnrecognisedList extends ConsumerWidget {
  final List<String> lines;
  const UnrecognisedList({super.key, required this.lines});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (lines.isEmpty) return const SizedBox.shrink();
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      title: Text(
        '${lines.length} line${lines.length == 1 ? '' : 's'} we didn’t recognise',
        style: AppTypography.cardTitle,
      ),
      subtitle: Text(
        'Not saved. Add them as tests, or suggest the test to us.',
        style: AppTypography.caption,
      ),
      children: [
        for (final l in lines)
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(l, style: AppTypography.bodySecondary),
            trailing: TextButton(
              onPressed: () => showSuggestTestDialog(
                context,
                ref,
                initialName: l.split(RegExp(r'\s{2,}')).first,
              ),
              child: const Text('Suggest'),
            ),
          ),
      ],
    );
  }
}
