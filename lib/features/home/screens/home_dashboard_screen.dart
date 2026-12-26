import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/route_constants.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_typography.dart';
import '../../../app/theme/vital_module_colors.dart';
import '../../../core/auth/auth_controller.dart';
import '../../../core/config/module_registry.dart';
import '../../../core/models/domain_config.dart';
import '../../../core/models/member.dart';
import '../../../core/models/vital_series.dart';
import '../../../core/state/active_member_provider.dart';
import '../../../core/state/api_providers.dart';
import '../../../core/state/doctor_providers.dart';
import '../../../core/state/lab_providers.dart';
import '../../../core/state/vitals_providers.dart';
import '../../../core/widgets/active_member_bar.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/hk_card.dart';
import '../../../core/widgets/hk_empty_state.dart';
import '../../../core/widgets/hk_section_header.dart';
import '../../../core/widgets/load_error_view.dart';
import '../../../core/widgets/shimmer_loading.dart';
import '../../body/widgets/body_insights_card.dart';
import '../../labs/widgets/add_lab_choice.dart';
import '../../labs/widgets/pending_uploads.dart';
import '../../vitals/config/vital_chart_config.dart';
import '../../vitals/vital_format.dart';
import '../../vitals/widgets/health_zone_badge.dart';

/// Central family healthcare command centre answering:
/// 1. Whose health information am I viewing?
/// 2. What important real information is available?
/// 3. What should I do next?
class HomeDashboardScreen extends ConsumerWidget {
  const HomeDashboardScreen({super.key});

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(authProvider.select((s) => s.me));
    final membersAsync = ref.watch(membersProvider);
    final activeMember = ref.watch(activeMemberProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: membersAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.only(top: 24),
            child: ShimmerLoading(itemCount: 4),
          ),
          error: (e, _) => LoadErrorView(
            error: e,
            onRetry: () => ref.invalidate(membersProvider),
          ),
          data: (members) {
            if (members.isEmpty) {
              return EmptyStateWidget(
                icon: Icons.people_outline_rounded,
                title: 'Add your first family member',
                description:
                    'Set up a profile to start organising medical records, lab reports, and vitals.',
                ctaLabel: 'Add Family Member',
                onCta: () => context.push(Routes.addFamilyMember),
              );
            }

            final member = activeMember ?? members.first;
            final firstName = (me?.name ?? member.name).trim().split(' ').first;

            return RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(membersProvider);
                ref.invalidate(summaryProvider(member.id));
                ref.invalidate(vitalsSummaryProvider(member.id));
                ref.invalidate(labSummaryProvider(member.id));
                ref.invalidate(labReportsProvider(member.id));
                ref.invalidate(doctorsProvider);
              },
              child: ListView(
                padding: const EdgeInsets.only(bottom: 32),
                children: [
                  _DashboardHeader(
                    greeting: _greeting(),
                    userName: firstName,
                    onManageFamily: () => context.push(Routes.family),
                  ),
                  const SizedBox(height: 6),
                  ActiveMemberBar(
                    activeMemberId: member.id,
                    onAddMember: () => context.push(Routes.addFamilyMember),
                  ),
                  const SizedBox(height: 18),
                  _ActiveMemberBanner(
                    member: member,
                    colorIndex: members.indexOf(member).clamp(0, 99),
                    onOpenOverview: () =>
                        context.push(Routes.healthOverview(member.id)),
                  ),
                  const SizedBox(height: 18),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimens.spacingL,
                    ),
                    child: _QuickActionsRow(
                      memberId: member.id,
                      onAddRecord: () => _pickQuickModule(
                        context,
                        title: 'Add a medical record',
                        modules: ModuleRegistry.quickHealthModules,
                        onPick: (m) => context.push(
                          m.domainKey == 'lab_result'
                              ? Routes.labs(member.id)
                              : Routes.healthAdd(m.domainKey, member.id),
                        ),
                      ),
                      onLogVital: () => _pickQuickModule(
                        context,
                        title: 'Log a health vital',
                        modules: ModuleRegistry.vitalOverviewModules,
                        onPick: (m) => context.push(
                          Routes.healthAdd(m.domainKey, member.id),
                        ),
                      ),
                      onUploadLab: () =>
                          showAddLabChoice(context, ref, member.id),
                      onDoctors: () => context.push(Routes.doctors),
                    ),
                  ),
                  const SizedBox(height: 14),
                  PendingUploads(memberId: member.id),
                  _FlaggedLabsBanner(member: member),
                  BodyInsightsCard(member: member),
                  const SizedBox(height: 18),
                  _VitalsSnapshotSection(member: member),
                  const SizedBox(height: 22),
                  _RecordsOverviewSection(member: member),
                  const SizedBox(height: 22),
                  const _CareTeamSection(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _pickQuickModule(
    BuildContext context, {
    required String title,
    required List<DomainConfig> modules,
    required ValueChanged<DomainConfig> onPick,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (c) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.65,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        builder: (_, controller) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(title, style: AppTypography.detailTitle),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.separated(
                controller: controller,
                padding: const EdgeInsets.all(16),
                itemCount: modules.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (_, i) {
                  final m = modules[i];
                  final colors = VitalModuleColors.getColors(m.domainKey);
                  return HkCard(
                    radius: AppDimens.radiusTile,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    showShadow: false,
                    onTap: () {
                      Navigator.pop(c);
                      onPick(m);
                    },
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: colors.backgroundColor,
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: Icon(m.icon, size: 20, color: colors.iconTint),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(m.domainName,
                                  style: AppTypography.cardTitle),
                              Text(
                                m.shortDescription,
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
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  final String greeting;
  final String userName;
  final VoidCallback onManageFamily;

  const _DashboardHeader({
    required this.greeting,
    required this.userName,
    required this.onManageFamily,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimens.spacingL,
        14,
        AppDimens.spacingM,
        8,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('FAMILY HEALTH', style: AppTypography.eyebrow),
                const SizedBox(height: 4),
                Text(
                  '$greeting, $userName',
                  style: AppTypography.screenTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          TextButton.icon(
            onPressed: onManageFamily,
            icon: const Icon(Icons.group_outlined, size: 18),
            label: const Text('Family'),
          ),
        ],
      ),
    );
  }
}

class _ActiveMemberBanner extends StatelessWidget {
  final Member member;
  final int colorIndex;
  final VoidCallback onOpenOverview;

  const _ActiveMemberBanner({
    required this.member,
    required this.colorIndex,
    required this.onOpenOverview,
  });

  @override
  Widget build(BuildContext context) {
    final role = member.isSelf ? 'Primary profile' : member.relationLabel;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.spacingL),
      child: HkCard(
        large: true,
        padding: const EdgeInsets.all(16),
        onTap: onOpenOverview,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'VIEWING HEALTH PROFILE',
                    style: AppTypography.eyebrow.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    member.name,
                    style: AppTypography.detailTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$role · ${member.age} yrs',
                    style: AppTypography.bodySecondary,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primaryContainer,
                borderRadius: BorderRadius.circular(AppDimens.radiusPill),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Overview',
                    style: AppTypography.chip.copyWith(
                      color: AppColors.primaryDark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 16,
                    color: AppColors.primaryDark,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionsRow extends StatelessWidget {
  final String memberId;
  final VoidCallback onAddRecord;
  final VoidCallback onLogVital;
  final VoidCallback onUploadLab;
  final VoidCallback onDoctors;

  const _QuickActionsRow({
    required this.memberId,
    required this.onAddRecord,
    required this.onLogVital,
    required this.onUploadLab,
    required this.onDoctors,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _QuickActionTile(
            icon: Icons.monitor_heart_outlined,
            label: 'Log Vital',
            hue: AppColors.hueHeartRate,
            onTap: onLogVital,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickActionTile(
            icon: Icons.upload_file_outlined,
            label: 'Lab PDF',
            hue: AppColors.primary,
            onTap: onUploadLab,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickActionTile(
            icon: Icons.note_add_outlined,
            label: 'Record',
            hue: AppColors.blueAccent,
            onTap: onAddRecord,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickActionTile(
            icon: Icons.medical_services_outlined,
            label: 'Doctors',
            hue: AppColors.hueSleep,
            onTap: onDoctors,
          ),
        ),
      ],
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color hue;
  final VoidCallback onTap;

  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.hue,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: HkCard(
        radius: AppDimens.radiusTile,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.tint(hue, 0.12),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, size: 20, color: hue),
            ),
            const SizedBox(height: 7),
            Text(
              label,
              style: AppTypography.captionSmall.copyWith(
                color: AppColors.ink,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _FlaggedLabsBanner extends ConsumerWidget {
  final Member member;
  const _FlaggedLabsBanner({required this.member});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tests = ref.watch(labSummaryProvider(member.id)).valueOrNull;
    if (tests == null || tests.isEmpty) return const SizedBox.shrink();
    final flagged = tests.where((t) => t.latest.isFlagged).length;
    if (flagged == 0) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimens.spacingL,
        4,
        AppDimens.spacingL,
        8,
      ),
      child: HkCard(
        color: AppColors.warningBg,
        borderColor: AppColors.warningBorder,
        showShadow: false,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        onTap: () => context.push(Routes.labs(member.id)),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.biotech_outlined,
                color: AppColors.warning,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$flagged lab result${flagged == 1 ? '' : 's'} outside reference range',
                    style: AppTypography.cardTitle.copyWith(
                      fontSize: 13.5,
                      color: AppColors.warning,
                    ),
                  ),
                  Text(
                    'Review ${member.name.split(' ').first}’s latest lab values',
                    style: AppTypography.caption,
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.warning),
          ],
        ),
      ),
    );
  }
}

class _VitalsSnapshotSection extends ConsumerWidget {
  final Member member;
  const _VitalsSnapshotSection({required this.member});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vitalsAsync = ref.watch(vitalsSummaryProvider(member.id));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.spacingL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HkSectionHeader(
            title: 'Latest vitals',
            trailingText: 'All vitals',
            onTrailingTap: () => context.go(Routes.vitals),
          ),
          const SizedBox(height: 8),
          vitalsAsync.when(
            loading: () => const ShimmerLoading(
              itemCount: 2,
              padding: EdgeInsets.zero,
            ),
            error: (_, __) => HkCard(
              showShadow: false,
              padding: const EdgeInsets.all(14),
              onTap: () => ref.invalidate(vitalsSummaryProvider(member.id)),
              child: Row(
                children: [
                  const Icon(Icons.refresh_rounded, color: AppColors.primary),
                  const SizedBox(width: 10),
                  Text(
                    'Tap to reload vitals',
                    style: AppTypography.bodySecondary,
                  ),
                ],
              ),
            ),
            data: (cards) {
              final tracked = cards.where((c) => c.hasReadings).toList()
                ..sort((a, b) => b.latestDate!.compareTo(a.latestDate!));
              if (tracked.isEmpty) {
                return HkEmptyState(
                  icon: Icons.monitor_heart_outlined,
                  title: 'No vitals logged yet',
                  description:
                      'Track blood pressure, heart rate, blood glucose, weight, or temperature for ${member.name.split(' ').first}.',
                  ctaLabel: 'Open Vitals',
                  onCta: () => context.go(Routes.vitals),
                );
              }
              final top = tracked.take(3).toList();
              return Column(
                children: [
                  for (final v in top) ...[
                    _CompactVitalTile(memberId: member.id, summary: v),
                    const SizedBox(height: 8),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _CompactVitalTile extends StatelessWidget {
  final String memberId;
  final VitalSummary summary;

  const _CompactVitalTile({
    required this.memberId,
    required this.summary,
  });

  @override
  Widget build(BuildContext context) {
    final module = ModuleRegistry.getModuleByKey(summary.module);
    final config = VitalChartConfig.getConfig(summary.module);
    final colors = VitalModuleColors.getColors(summary.module);
    final primary = summary.metrics.first;
    final decimals = config?.decimalPlaces ?? 1;
    final latest = summary.latestValues[primary.key];
    final zones = config?.healthZones;
    // Blood pressure: the diastolic counts too (the reading takes the higher category).
    final second = summary.metrics.length > 1 ? summary.metrics[1] : null;
    final secondLatest =
        second == null ? null : summary.latestValues[second.key];

    return HkCard(
      radius: AppDimens.radiusTile,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      onTap: () => context.push(Routes.vitalChart(summary.module, memberId)),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: colors.backgroundColor,
              borderRadius: BorderRadius.circular(AppDimens.radiusChip),
            ),
            child: Icon(
              module?.icon ?? Icons.monitor_heart_outlined,
              color: colors.iconTint,
              size: 21,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  module?.domainName ?? summary.module,
                  style: AppTypography.cardTitle,
                ),
                const SizedBox(height: 2),
                Text(
                  VitalFormat.when(summary.latestDate!),
                  style: AppTypography.caption,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: VitalFormat.values(
                        summary.metrics,
                        summary.latestValues,
                        decimals: decimals,
                      ),
                      style: AppTypography.metricSmall,
                    ),
                    TextSpan(
                      text: ' ${VitalFormat.unit(summary.metrics)}',
                      style: AppTypography.captionSmall,
                    ),
                  ],
                ),
              ),
              if (zones != null && latest != null) ...[
                const SizedBox(height: 4),
                HealthZoneBadge(
                  zones: zones,
                  value: latest,
                  compact: true,
                  secondaryZones: config?.secondaryHealthZones,
                  secondaryValue: secondLatest,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _RecordsOverviewSection extends ConsumerWidget {
  final Member member;
  const _RecordsOverviewSection({required this.member});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final counts =
        ref.watch(summaryProvider(member.id)).valueOrNull ?? const {};
    final labCount =
        ref.watch(labReportsProvider(member.id)).valueOrNull?.length ?? 0;

    final featuredKeys = [
      'medical_visit',
      'appointment',
      'prescription',
      'medication',
      'allergy',
      'vaccine',
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.spacingL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HkSectionHeader(
            title: 'Medical records',
            trailingText: 'Browse all',
            onTrailingTap: () => context.go(Routes.records),
          ),
          const SizedBox(height: 8),
          HkCard(
            radius: AppDimens.radiusTile,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            onTap: () => context.push(Routes.labs(member.id)),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: VitalModuleColors.getBackgroundColor('lab_result'),
                    borderRadius: BorderRadius.circular(AppDimens.radiusChip),
                  ),
                  child: Icon(
                    Icons.biotech_outlined,
                    color: VitalModuleColors.getIconTint('lab_result'),
                    size: 21,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Lab Reports & Trends',
                          style: AppTypography.cardTitle),
                      Text(
                        labCount == 0
                            ? 'Upload PDF or enter test results'
                            : '$labCount report${labCount == 1 ? '' : 's'} saved',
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
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final key in featuredKeys)
                if (ModuleRegistry.getModuleByKey(key) case final mod?)
                  _CategoryPill(
                    module: mod,
                    count: counts[key] ?? 0,
                    onTap: () =>
                        context.push(Routes.healthList(key, member.id)),
                  ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CategoryPill extends StatelessWidget {
  final DomainConfig module;
  final int count;
  final VoidCallback onTap;

  const _CategoryPill({
    required this.module,
    required this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = VitalModuleColors.getColors(module.domainKey);
    return HkCard(
      radius: AppDimens.radiusPill,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      showShadow: false,
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(module.icon, size: 16, color: colors.iconTint),
          const SizedBox(width: 7),
          Text(
            count > 0 ? '${module.domainName} ($count)' : module.domainName,
            style: AppTypography.chip.copyWith(color: AppColors.ink),
          ),
        ],
      ),
    );
  }
}

class _CareTeamSection extends ConsumerWidget {
  const _CareTeamSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final doctors = ref.watch(doctorsProvider).valueOrNull;
    final count = doctors?.length ?? 0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.spacingL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HkSectionHeader(
            title: 'Care team',
            trailingText: 'Manage',
            onTrailingTap: () => context.push(Routes.doctors),
          ),
          const SizedBox(height: 8),
          HkCard(
            radius: AppDimens.radiusTile,
            padding: const EdgeInsets.all(14),
            onTap: () => context.push(Routes.doctors),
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
                    Icons.medical_services_outlined,
                    color: AppColors.blueAccent,
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('My Doctors', style: AppTypography.cardTitle),
                      const SizedBox(height: 2),
                      Text(
                        count == 0
                            ? 'Save your family’s doctors for quick calling & visit links'
                            : '$count doctor${count == 1 ? '' : 's'} shared across family',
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
    );
  }
}
