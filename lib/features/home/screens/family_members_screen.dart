import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/route_constants.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/auth/auth_controller.dart';
import '../../../core/state/active_member_provider.dart';
import '../../../core/state/api_providers.dart';
import '../../../core/widgets/animated_fab.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/hk_card.dart';
import '../../../core/widgets/load_error_view.dart';
import '../../../core/widgets/person_card.dart';
import '../../../core/widgets/shimmer_loading.dart';
import '../../../core/widgets/standard_app_header.dart';

class FamilyMembersScreen extends ConsumerWidget {
  const FamilyMembersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final members = ref.watch(membersProvider);
    final me = ref.watch(authProvider.select((s) => s.me));
    final maxMembers = me?.maxFamilyMembers;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          StandardAppHeader(
            title: 'Family Members',
            subtitle: maxMembers != null && members.valueOrNull != null
                ? '${members.valueOrNull!.length} of $maxMembers profiles used'
                : 'Manage profiles and switch health views',
            onBack: context.canPop() ? () => context.pop() : null,
          ),
          Expanded(
            child: members.when(
              loading: () => const ShimmerLoading(),
              error: (e, _) => LoadErrorView(
                error: e,
                onRetry: () => ref.invalidate(membersProvider),
              ),
              data: (list) => list.isEmpty
                  ? EmptyStateWidget(
                      icon: Icons.people_outline_rounded,
                      title: 'No Family Members Yet',
                      description:
                          'Add your first family member to start tracking health records.',
                      ctaLabel: 'Add Family Member',
                      onCta: () => context.push(Routes.addFamilyMember),
                    )
                  : RefreshIndicator(
                      onRefresh: () => ref.refresh(membersProvider.future),
                      child: ListView(
                        padding: const EdgeInsets.only(top: 6, bottom: 96),
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                              AppDimens.spacingL,
                              4,
                              AppDimens.spacingL,
                              10,
                            ),
                            child: HkCard(
                              color: AppColors.primarySoft,
                              borderColor: AppColors.primarySoftBorder,
                              showShadow: false,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.shield_outlined,
                                    size: 18,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      'Each family member’s records, labs, and vitals are kept strictly separate.',
                                      style: AppTypography.caption.copyWith(
                                        color: AppColors.primaryDark,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          for (var i = 0; i < list.length; i++)
                            PersonCard(
                              name: list[i].name,
                              subtitle: list[i].isSelf
                                  ? 'You'
                                  : list[i].relationLabel,
                              trailingText: '${list[i].age} yrs',
                              colorIndex: i,
                              isSelf: list[i].isSelf,
                              onTap: () {
                                ref
                                    .read(selectedMemberIdProvider.notifier)
                                    .state = list[i].id;
                                context.push(Routes.healthOverview(list[i].id));
                              },
                              onEdit: () => context.push(
                                Routes.editFamilyMember(list[i].id),
                              ),
                            ),
                        ],
                      ),
                    ),
            ),
          ),
        ],
      ),
      floatingActionButton: AnimatedFab(
        tooltip: 'Add Family Member',
        onPressed: () => context.push(Routes.addFamilyMember),
      ),
    );
  }
}
