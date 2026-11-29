import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/route_constants.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/models/lab.dart';
import '../../../core/state/lab_providers.dart';
import '../../../core/widgets/hk_card.dart';
import '../../../core/widgets/hk_confirm_dialog.dart';
import '../../../core/widgets/load_error_view.dart';
import '../../../core/widgets/standard_app_header.dart';
import '../lab_format.dart';
import '../widgets/edit_result_sheet.dart';
import '../widgets/lab_result_tile.dart';

/// One report: its results grouped by panel, each with where its range came from.
class LabReportScreen extends ConsumerWidget {
  final String reportId;

  const LabReportScreen({super.key, required this.reportId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final report = ref.watch(labReportProvider(reportId));
    final loaded = report.valueOrNull;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          StandardAppHeader(
            title: 'Lab Report',
            onBack: () => context.pop(),
            actions: [
              if (loaded != null)
                IconButton(
                  tooltip: 'Delete report',
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.error,
                  ),
                  onPressed: () => _delete(context, ref, loaded),
                ),
            ],
          ),
          Expanded(
            child: report.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => LoadErrorView(
                error: e,
                onRetry: () => ref.invalidate(labReportProvider(reportId)),
              ),
              data: (r) => _body(context, r),
            ),
          ),
        ],
      ),
    );
  }

  Widget _body(BuildContext context, LabReport r) {
    final rows = <Widget>[
      Padding(
        padding: const EdgeInsets.fromLTRB(
          AppDimens.spacingL,
          AppDimens.spacingS,
          AppDimens.spacingL,
          8,
        ),
        child: HkCard(
          large: true,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('LAB REPORT SUMMARY', style: AppTypography.eyebrow),
              const SizedBox(height: 6),
              Text(
                DateFormat('d MMMM yyyy').format(r.reportDate),
                style: AppTypography.detailTitle,
              ),
              if (r.labName != null) ...[
                const SizedBox(height: 2),
                Text(r.labName!, style: AppTypography.bodySecondary),
              ],
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _MetaPill(
                    label: LabFormat.results(r.resultCount),
                    color: AppColors.primaryDark,
                    bg: AppColors.primaryContainer,
                  ),
                  if (r.flaggedCount > 0)
                    _MetaPill(
                      label: '${r.flaggedCount} outside range',
                      color: AppColors.error,
                      bg: AppColors.errorBg,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    ];

    String? category;
    for (final res in r.results) {
      if (res.category != category) {
        category = res.category;
        rows.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppDimens.spacingL,
              14,
              AppDimens.spacingL,
              6,
            ),
            child: Text(
              category.toUpperCase(),
              style: AppTypography.eyebrow.copyWith(color: AppColors.primary),
            ),
          ),
        );
      }
      rows.add(
        LabResultTile(
          result: res,
          trailingNote: LabFormat.entered(res),
          onTap: () => context.push(Routes.labTest(res.memberId, res.testId)),
          onEdit: () => showEditResultSheet(context, res),
        ),
      );
    }

    rows.add(
      Padding(
        padding: const EdgeInsets.all(AppDimens.spacingL),
        child: HkCard(
          color: AppColors.surfaceMuted,
          showShadow: false,
          padding: const EdgeInsets.all(14),
          child: Text(
            'Flags compare each result with the range printed on your report, or published guideline cut-offs where '
            'shown. Not medical advice — talk to your doctor about your results.',
            style: AppTypography.caption,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
    return ListView(padding: const EdgeInsets.only(bottom: 24), children: rows);
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, LabReport r) async {
    final ok = await showHkConfirmDialog(
      context,
      icon: Icons.delete_outline_rounded,
      title: 'Delete this report?',
      message: r.resultCount == 1
          ? 'The result in this report will be deleted.'
          : 'All ${r.resultCount} results in this report will be deleted.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!ok) return;
    try {
      await ref.read(labActionsProvider).deleteReport(r);
      if (context.mounted) context.pop();
    } catch (e) {
      if (context.mounted) showMessage(context, '$e');
    }
  }
}

class _MetaPill extends StatelessWidget {
  final String label;
  final Color color;
  final Color bg;

  const _MetaPill({
    required this.label,
    required this.color,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppDimens.radiusPill),
      ),
      child: Text(
        label,
        style: AppTypography.captionSmall.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
