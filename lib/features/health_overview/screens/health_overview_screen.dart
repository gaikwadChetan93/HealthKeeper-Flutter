import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/route_constants.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_typography.dart';
import '../../../app/theme/vital_module_colors.dart';
import '../../../core/config/module_registry.dart';
import '../../../core/models/domain_config.dart';
import '../../../core/state/api_providers.dart';
import '../../../core/state/lab_providers.dart';
import '../../../core/widgets/colored_avatar.dart';
import '../../../core/widgets/hk_card.dart';
import '../../../core/widgets/hk_section_header.dart';
import '../../../core/widgets/standard_app_header.dart';
import '../../vitals/widgets/vitals_dashboard.dart';

class HealthOverviewScreen extends ConsumerStatefulWidget {
  final String memberId;
  const HealthOverviewScreen({super.key, required this.memberId});

  @override
  ConsumerState<HealthOverviewScreen> createState() =>
      _HealthOverviewScreenState();
}

class _HealthOverviewScreenState extends ConsumerState<HealthOverviewScreen> {
  int _selectedTab = 0;

  static const _groups = <({String title, List<String> keys})>[
    (title: 'Visits & Appointments', keys: ['medical_visit', 'appointment']),
    (
      title: 'Medications & Prescriptions',
      keys: ['medication', 'prescription']
    ),
    (
      title: 'Medical History & Immunisation',
      keys: ['medical_history', 'allergy', 'vaccine', 'surgery'],
    ),
    (title: 'Diagnostics & Imaging', keys: ['lab_result', 'radiology_result']),
  ];

  @override
  Widget build(BuildContext context) {
    final member = ref.watch(memberProvider(widget.memberId));
    final members = ref.watch(membersProvider).valueOrNull ?? const [];
    final colorIndex =
        members.indexWhere((m) => m.id == widget.memberId).clamp(0, 99);
    final counts =
        ref.watch(summaryProvider(widget.memberId)).valueOrNull ?? const {};
    final labReports =
        ref.watch(labReportsProvider(widget.memberId)).valueOrNull?.length;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          StandardAppHeader(
            title: 'Health Overview',
            onBack: () => context.pop(),
            actions: [
              IconButton(
                tooltip: 'Body Insights',
                icon: const Icon(Icons.accessibility_new_rounded),
                onPressed: () => context.push(Routes.body(widget.memberId)),
              ),
              if (member != null)
                IconButton(
                  tooltip: 'Edit profile',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () =>
                      context.push(Routes.editFamilyMember(member.id)),
                ),
            ],
          ),
          if (member != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimens.spacingL,
                4,
                AppDimens.spacingL,
                12,
              ),
              child: HkCard(
                padding: const EdgeInsets.all(14),
                showShadow: false,
                child: Row(
                  children: [
                    ColoredAvatar(
                      name: member.name,
                      colorIndex: colorIndex,
                      size: 48,
                      active: member.isSelf,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            member.name,
                            style:
                                AppTypography.cardTitle.copyWith(fontSize: 16),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${member.isSelf ? 'Primary profile' : member.relationLabel} · ${member.age} yrs',
                            style: AppTypography.caption,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppDimens.spacingL),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<int>(
                segments: const [
                  ButtonSegment(
                    value: 0,
                    label: Text('Medical Records'),
                    icon: Icon(Icons.folder_copy_outlined, size: 18),
                  ),
                  ButtonSegment(
                    value: 1,
                    label: Text('Vitals'),
                    icon: Icon(Icons.monitor_heart_outlined, size: 18),
                  ),
                ],
                selected: {_selectedTab},
                onSelectionChanged: (v) =>
                    setState(() => _selectedTab = v.first),
                showSelectedIcon: false,
              ),
            ),
          ),
          const SizedBox(height: AppDimens.spacingS),
          Expanded(
            child: _selectedTab == 1
                ? VitalsDashboard(memberId: widget.memberId)
                : ListView(
                    padding: const EdgeInsets.only(top: 6, bottom: 32),
                    children: [
                      for (final group in _groups) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppDimens.spacingL,
                            8,
                            AppDimens.spacingL,
                            8,
                          ),
                          child: HkSectionHeader(title: group.title),
                        ),
                        for (final key in group.keys)
                          if (ModuleRegistry.getModuleByKey(key) case final m?)
                            _OverviewModuleTile(
                              config: m,
                              count: key == 'lab_result'
                                  ? labReports
                                  : counts[key] ?? 0,
                              countLabel:
                                  key == 'lab_result' ? 'report' : 'record',
                              onTap: () => context.push(
                                key == 'lab_result'
                                    ? Routes.labs(widget.memberId)
                                    : Routes.healthList(
                                        m.domainKey,
                                        widget.memberId,
                                      ),
                              ),
                            ),
                        const SizedBox(height: 8),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _OverviewModuleTile extends StatelessWidget {
  final DomainConfig config;
  final int? count;
  final String countLabel;
  final VoidCallback onTap;

  const _OverviewModuleTile({
    required this.config,
    required this.count,
    required this.countLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = VitalModuleColors.getColors(config.domainKey);
    final label = count == null
        ? ''
        : count == 0
            ? 'No ${countLabel}s'
            : '$count $countLabel${count == 1 ? '' : 's'}';

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.spacingL,
        vertical: 4,
      ),
      child: HkCard(
        radius: AppDimens.radiusTile,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        onTap: onTap,
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: colors.backgroundColor,
                borderRadius: BorderRadius.circular(AppDimens.radiusChip),
              ),
              child: Icon(config.icon, color: colors.iconTint, size: 21),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(config.domainName, style: AppTypography.cardTitle),
                  Text(config.shortDescription, style: AppTypography.caption),
                ],
              ),
            ),
            if (label.isNotEmpty)
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 108),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: (count ?? 0) > 0
                        ? AppColors.primaryContainer
                        : AppColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(AppDimens.radiusPill),
                  ),
                  child: Text(
                    label,
                    style: AppTypography.captionSmall.copyWith(
                      color: (count ?? 0) > 0
                          ? AppColors.primaryDark
                          : AppColors.textMuted,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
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
