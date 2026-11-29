import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/route_constants.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/state/active_member_provider.dart';
import '../../../core/state/api_providers.dart';
import '../../../core/widgets/active_member_bar.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/load_error_view.dart';
import '../../../core/widgets/shimmer_loading.dart';
import '../widgets/vitals_dashboard.dart';

/// Top-level Vitals tab with persistent active-member switcher.
class VitalsHubScreen extends ConsumerWidget {
  const VitalsHubScreen({super.key});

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
            child: ShimmerLoading(itemCount: 4),
          ),
          error: (e, _) => LoadErrorView(
            error: e,
            onRetry: () => ref.invalidate(membersProvider),
          ),
          data: (members) {
            if (members.isEmpty) {
              return EmptyStateWidget(
                icon: Icons.monitor_heart_outlined,
                title: 'No Family Members Yet',
                description:
                    'Add a family member first to start tracking blood pressure, heart rate, and other vitals.',
                ctaLabel: 'Add Family Member',
                onCta: () => context.push(Routes.addFamilyMember),
              );
            }

            final member = activeMember ?? members.first;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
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
                      Text('HEALTH VITALS', style: AppTypography.eyebrow),
                      const SizedBox(height: 4),
                      Text(
                        '${member.name.split(' ').first}’s Vitals',
                        style: AppTypography.screenTitle,
                      ),
                    ],
                  ),
                ),
                ActiveMemberBar(
                  activeMemberId: member.id,
                  onAddMember: () => context.push(Routes.addFamilyMember),
                ),
                const SizedBox(height: 10),
                Expanded(child: VitalsDashboard(memberId: member.id)),
              ],
            );
          },
        ),
      ),
    );
  }
}
