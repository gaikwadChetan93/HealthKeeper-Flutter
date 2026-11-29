import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_dimens.dart';
import '../../app/theme/app_shadows.dart';
import '../../app/theme/app_typography.dart';
import '../models/member.dart';
import '../state/active_member_provider.dart';
import '../state/api_providers.dart';
import 'colored_avatar.dart';

/// Persistent horizontal family-member switcher that ensures caregivers
/// always see whose health records or vitals they are viewing or editing.
class ActiveMemberBar extends ConsumerWidget {
  final String? activeMemberId;
  final ValueChanged<Member>? onSelected;
  final VoidCallback? onAddMember;
  final EdgeInsetsGeometry padding;

  const ActiveMemberBar({
    super.key,
    this.activeMemberId,
    this.onSelected,
    this.onAddMember,
    this.padding = const EdgeInsets.symmetric(horizontal: AppDimens.spacingL),
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final members = ref.watch(membersProvider).valueOrNull ?? const <Member>[];
    if (members.isEmpty) return const SizedBox.shrink();

    final current = activeMemberId ?? ref.watch(activeMemberProvider)?.id;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(
        children: [
          for (var i = 0; i < members.length; i++) ...[
            _MemberChip(
              member: members[i],
              colorIndex: i,
              selected: members[i].id == current,
              onTap: () {
                ref.read(selectedMemberIdProvider.notifier).state =
                    members[i].id;
                onSelected?.call(members[i]);
              },
            ),
            const SizedBox(width: 8),
          ],
          if (onAddMember != null) _AddMemberChip(onTap: onAddMember!),
        ],
      ),
    );
  }
}

class _MemberChip extends StatelessWidget {
  final Member member;
  final int colorIndex;
  final bool selected;
  final VoidCallback onTap;

  const _MemberChip({
    required this.member,
    required this.colorIndex,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final role = member.isSelf ? 'You' : member.relationLabel;
    return Semantics(
      button: true,
      selected: selected,
      label: '${member.name}, $role',
      child: Material(
        color: selected ? AppColors.navy : AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusPill),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppDimens.radiusPill),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.fromLTRB(6, 5, 14, 5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppDimens.radiusPill),
              border: Border.all(
                color: selected ? AppColors.navy : AppColors.border,
              ),
              boxShadow: selected ? AppShadows.card : AppShadows.subtle,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ColoredAvatar(
                  name: member.name,
                  colorIndex: colorIndex,
                  size: 34,
                ),
                const SizedBox(width: 9),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      member.name.split(' ').first,
                      style: AppTypography.chip.copyWith(
                        color: selected ? AppColors.onPrimary : AppColors.ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      role,
                      style: AppTypography.captionSmall.copyWith(
                        fontSize: 10,
                        color:
                            selected ? AppColors.cyanGlow : AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AddMemberChip extends StatelessWidget {
  final VoidCallback onTap;
  const _AddMemberChip({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Add family member',
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusPill),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppDimens.radiusPill),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppDimens.radiusPill),
              border: Border.all(color: AppColors.borderDashed),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.person_add_alt_1_outlined,
                  size: 17,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 6),
                Text(
                  'Add',
                  style: AppTypography.chip.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact banner shown inside member-scoped pushed screens so users always
/// have unmistakable context of whose records/vitals they are editing.
class ActiveMemberContextPill extends StatelessWidget {
  final Member member;
  final int colorIndex;
  final VoidCallback? onTap;

  const ActiveMemberContextPill({
    super.key,
    required this.member,
    this.colorIndex = 0,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final role = member.isSelf ? 'You' : member.relationLabel;
    return Material(
      color: AppColors.primarySoft,
      borderRadius: BorderRadius.circular(AppDimens.radiusPill),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimens.radiusPill),
        child: Container(
          padding: const EdgeInsets.fromLTRB(6, 4, 12, 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppDimens.radiusPill),
            border: Border.all(color: AppColors.primarySoftBorder),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ColoredAvatar(
                name: member.name,
                colorIndex: colorIndex,
                size: 26,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  '${member.name} · $role',
                  style: AppTypography.captionSmall.copyWith(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (onTap != null) ...[
                const SizedBox(width: 4),
                const Icon(
                  Icons.swap_horiz_rounded,
                  size: 16,
                  color: AppColors.primary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
