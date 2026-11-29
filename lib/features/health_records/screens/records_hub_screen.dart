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
import '../../../core/state/active_member_provider.dart';
import '../../../core/state/api_providers.dart';
import '../../../core/state/lab_providers.dart';
import '../../../core/widgets/active_member_bar.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/hk_card.dart';
import '../../../core/widgets/hk_section_header.dart';
import '../../../core/widgets/load_error_view.dart';
import '../../../core/widgets/shimmer_loading.dart';

/// Top-level Records tab: persistent active-member selector, featured Lab
/// Reports card, and logically grouped clinical & medical history modules.
class RecordsHubScreen extends ConsumerWidget {
  const RecordsHubScreen({super.key});

  static const _groups = <({String title, List<String> keys})>[
    (
      title: 'Visits & Appointments',
      keys: ['medical_visit', 'appointment'],
    ),
    (
      title: 'Medications & Prescriptions',
      keys: ['medication', 'prescription'],
    ),
    (
      title: 'Medical History & Immunisation',
      keys: ['medical_history', 'allergy', 'vaccine', 'surgery'],
    ),
    (
      title: 'Diagnostics & Imaging',
      keys: ['lab_result', 'radiology_result'],
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final membersAsync = ref.watch(membersProvider);
    final activeMember = ref.watch(activeMemberProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: membersAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.only(top: 24),
            child: ShimmerLoading(itemCount: 5),
          ),
          error: (e, _) => LoadErrorView(
            error: e,
            onRetry: () => ref.invalidate(membersProvider),
          ),
          data: (members) {
            if (members.isEmpty) {
              return EmptyStateWidget(
                icon: Icons.folder_copy_outlined,
                title: 'No Family Members Yet',
                description:
                    'Add a family member first to view and organise their medical records.',
                ctaLabel: 'Add Family Member',
                onCta: () => context.push(Routes.addFamilyMember),
              );
            }

            final member = activeMember ?? members.first;
            final counts =
                ref.watch(summaryProvider(member.id)).valueOrNull ?? const {};
            final labCount =
                ref.watch(labReportsProvider(member.id)).valueOrNull?.length;

            return RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(summaryProvider(member.id));
                ref.invalidate(labReportsProvider(member.id));
              },
              child: ListView(
                padding: const EdgeInsets.only(bottom: 32),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppDimens.spacingL,
                      14,
                      AppDimens.spacingL,
                      10,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('MEDICAL RECORDS', style: AppTypography.eyebrow),
                        const SizedBox(height: 4),
                        Text(
                          '${member.name.split(' ').first}’s Records',
                          style: AppTypography.screenTitle,
                        ),
                      ],
                    ),
                  ),
                  ActiveMemberBar(
                    activeMemberId: member.id,
                    onAddMember: () => context.push(Routes.addFamilyMember),
                  ),
                  const SizedBox(height: 16),
                  for (final group in _groups) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppDimens.spacingL,
                        6,
                        AppDimens.spacingL,
                        8,
                      ),
                      child: HkSectionHeader(title: group.title),
                    ),
                    for (final key in group.keys)
                      if (ModuleRegistry.getModuleByKey(key) case final mod?)
                        _ModuleListTile(
                          config: mod,
                          count:
                              key == 'lab_result' ? labCount : counts[key] ?? 0,
                          countLabel: key == 'lab_result' ? 'report' : 'record',
                          onTap: () => context.push(
                            key == 'lab_result'
                                ? Routes.labs(member.id)
                                : Routes.healthList(key, member.id),
                          ),
                        ),
                    const SizedBox(height: 10),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ModuleListTile extends StatelessWidget {
  final DomainConfig config;
  final int? count;
  final String countLabel;
  final VoidCallback onTap;

  const _ModuleListTile({
    required this.config,
    required this.count,
    required this.countLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = VitalModuleColors.getColors(config.domainKey);
    final countText = count == null
        ? 'Loading…'
        : count == 0
            ? 'No ${countLabel}s yet'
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
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: colors.backgroundColor,
                borderRadius: BorderRadius.circular(AppDimens.radiusChip),
              ),
              child: Icon(config.icon, color: colors.iconTint, size: 22),
            ),
            const SizedBox(width: 13),
            // The count sits under the description, so the name has the full width
            // and never breaks mid-word at large text sizes.
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(config.domainName, style: AppTypography.cardTitle),
                  const SizedBox(height: 2),
                  Text(
                    config.shortDescription,
                    style: AppTypography.caption,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: (count ?? 0) > 0
                          ? AppColors.primaryContainer
                          : AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(AppDimens.radiusPill),
                    ),
                    child: Text(
                      countText,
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
