import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/route_constants.dart';
import '../../../core/widgets/hk_confirm_dialog.dart';

/// Shown when the plan's family-member limit is reached (API code plan_limit).
Future<void> showMemberLimitDialog(BuildContext context, String message) async {
  final upgrade = await showHkConfirmDialog(
    context,
    icon: Icons.workspace_premium_outlined,
    title: 'Family member limit reached',
    message: '$message. Upgrade your plan to add more family members.',
    confirmLabel: 'See plans',
    cancelLabel: 'Not now',
  );
  if (upgrade && context.mounted) {
    context.push(Routes.paywall);
  }
}

/// Asks before deleting a family member and their records.
Future<bool> confirmDeleteMember(BuildContext context, String name) {
  return showHkConfirmDialog(
    context,
    icon: Icons.person_remove_outlined,
    title: 'Delete $name?',
    message:
        'Their health records, lab reports and uploaded files will be deleted too. '
        'They disappear from the app now and are removed from our servers within 30 days. '
        'This can’t be undone.',
    confirmLabel: 'Delete',
    destructive: true,
  );
}
