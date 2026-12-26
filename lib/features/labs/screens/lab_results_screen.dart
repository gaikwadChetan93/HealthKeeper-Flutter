import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/route_constants.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/models/lab.dart';
import '../../../core/state/api_providers.dart';
import '../../../core/state/lab_providers.dart';
import '../../../core/widgets/active_member_bar.dart';
import '../../../core/widgets/animated_fab.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/hk_card.dart';
import '../../../core/widgets/load_error_view.dart';
import '../../../core/widgets/shimmer_loading.dart';
import '../../../core/widgets/standard_app_header.dart';
import '../lab_format.dart';
import '../widgets/add_lab_choice.dart';
import '../widgets/lab_result_tile.dart';
import '../widgets/pending_uploads.dart';

/// A member's lab results: latest of each test grouped by panel, and reports.
class LabResultsScreen extends ConsumerStatefulWidget {
  final String memberId;

  const LabResultsScreen({super.key, required this.memberId});

  @override
  ConsumerState<LabResultsScreen> createState() => _LabResultsScreenState();
}

class _LabResultsScreenState extends ConsumerState<LabResultsScreen> {
  int _tab = 0;

  void _add() => showAddLabChoice(context, ref, widget.memberId);

  Widget _empty() => EmptyStateWidget(
        icon: Icons.biotech_outlined,
        title: 'No Lab Results Yet',
        description:
            'Upload a lab PDF or type in results to track how values change over time.',
        ctaLabel: 'Add Lab Results',
        onCta: _add,
      );

  @override
  Widget build(BuildContext context) {
    final member = ref.watch(memberProvider(widget.memberId));
    final members = ref.watch(membersProvider).valueOrNull ?? const [];
    final colorIndex =
        members.indexWhere((m) => m.id == widget.memberId).clamp(0, 99);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StandardAppHeader(
            title: 'Lab Results',
            onBack: () => context.pop(),
            actions: [
              IconButton(
                tooltip: 'Show on the body',
                icon: const Icon(Icons.accessibility_new_rounded),
                onPressed: () => context.push(Routes.body(widget.memberId)),
              ),
            ],
          ),
          if (member != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimens.spacingL,
                2,
                AppDimens.spacingL,
                8,
              ),
              child: ActiveMemberContextPill(
                member: member,
                colorIndex: colorIndex,
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppDimens.spacingL,
              0,
              AppDimens.spacingL,
              10,
            ),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<int>(
                segments: const [
                  ButtonSegment(
                    value: 0,
                    label: Text('By test'),
                    icon: Icon(Icons.biotech_outlined, size: 18),
                  ),
                  ButtonSegment(
                    value: 1,
                    label: Text('Reports'),
                    icon: Icon(Icons.description_outlined, size: 18),
                  ),
                ],
                selected: {_tab},
                showSelectedIcon: false,
                onSelectionChanged: (v) => setState(() => _tab = v.first),
              ),
            ),
          ),
          PendingUploads(memberId: widget.memberId),
          Expanded(child: _tab == 0 ? _byTest() : _reports()),
        ],
      ),
      floatingActionButton: AnimatedFab(
        tooltip: 'Add Lab Results',
        onPressed: _add,
      ),
    );
  }

  Widget _byTest() {
    final summary = ref.watch(labSummaryProvider(widget.memberId));
    return summary.when(
      loading: () => const ShimmerLoading(),
      error: (e, _) => LoadErrorView(
        error: e,
        onRetry: () => ref.invalidate(labSummaryProvider(widget.memberId)),
      ),
      data: (tests) {
        if (tests.isEmpty) return _empty();
        final flagged = tests.where((t) => t.latest.isFlagged).length;
        final rows = <Widget>[
          if (flagged > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimens.spacingL,
                2,
                AppDimens.spacingL,
                8,
              ),
              child: HkCard(
                color: AppColors.warningBg,
                borderColor: AppColors.warningBorder,
                showShadow: false,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: AppColors.warning,
                      size: 19,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '$flagged of ${tests.length} latest results are outside their reference range',
                        style: AppTypography.bodySecondary.copyWith(
                          color: AppColors.warning,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ];
        String? category;
        for (final t in tests) {
          if (t.category != category) {
            category = t.category;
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
                  style: AppTypography.eyebrow.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ),
            );
          }
          rows.add(
            LabResultTile(
              result: t.latest,
              showDate: true,
              trailingNote: _change(t),
              onTap: () =>
                  context.push(Routes.labTest(widget.memberId, t.testId)),
            ),
          );
        }
        rows.add(const SizedBox(height: 96));
        return RefreshIndicator(
          onRefresh: () =>
              ref.refresh(labSummaryProvider(widget.memberId).future),
          child: ListView(padding: EdgeInsets.zero, children: rows),
        );
      },
    );
  }

  String? _change(LabTestSummary t) {
    if (t.previousValue == null) {
      return t.count == 1 ? null : '${t.count} results';
    }
    final diff = t.latest.value - t.previousValue!;
    final arrow = diff.abs() < 1e-9 ? '→' : (diff > 0 ? '↑' : '↓');
    return '$arrow ${LabFormat.number(diff.abs(), t.latest.decimals + 1)} since last · ${t.count} results';
  }

  Widget _reports() {
    final reports = ref.watch(labReportsProvider(widget.memberId));
    return reports.when(
      loading: () => const ShimmerLoading(),
      error: (e, _) => LoadErrorView(
        error: e,
        onRetry: () => ref.invalidate(labReportsProvider(widget.memberId)),
      ),
      data: (list) => list.isEmpty
          ? _empty()
          : RefreshIndicator(
              onRefresh: () =>
                  ref.refresh(labReportsProvider(widget.memberId).future),
              child: ListView.builder(
                padding: const EdgeInsets.only(top: 4, bottom: 96),
                itemCount: list.length,
                itemBuilder: (_, i) => _ReportCard(report: list[i]),
              ),
            ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  final LabReport report;
  const _ReportCard({required this.report});

  @override
  Widget build(BuildContext context) {
    final meta = [
      if (report.labName != null) report.labName!,
      '${report.resultCount} result${report.resultCount == 1 ? '' : 's'}',
    ].join(' · ');

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.spacingL,
        vertical: 4,
      ),
      child: HkCard(
        radius: AppDimens.radiusTile,
        padding: const EdgeInsets.all(14),
        onTap: () => context.push(Routes.labReport(report.id)),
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
                Icons.description_outlined,
                color: AppColors.blueAccent,
                size: 22,
              ),
            ),
            const SizedBox(width: 13),
            // The flagged count sits under the date, so the date stays on one line at
            // large text sizes.
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormat('d MMM yyyy').format(report.reportDate),
                    style: AppTypography.cardTitle,
                  ),
                  const SizedBox(height: 2),
                  Text(meta, style: AppTypography.caption),
                  if (report.flaggedCount > 0) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.errorBg,
                        borderRadius:
                            BorderRadius.circular(AppDimens.radiusPill),
                        border: Border.all(color: AppColors.errorBorder),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.warning_amber_rounded,
                            size: 12,
                            color: AppColors.error,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              '${report.flaggedCount} flagged',
                              style: AppTypography.captionSmall.copyWith(
                                color: AppColors.error,
                                fontWeight: FontWeight.w700,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textFaint),
          ],
        ),
      ),
    );
  }
}
