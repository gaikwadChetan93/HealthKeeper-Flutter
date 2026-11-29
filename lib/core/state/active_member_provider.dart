import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/member.dart';
import 'api_providers.dart';

/// Holds the currently selected family member ID across Home, Records, and Vitals.
final selectedMemberIdProvider = StateProvider<String?>((ref) => null);

/// Resolves the active [Member]: uses [selectedMemberIdProvider] if valid,
/// otherwise falls back to the primary (`self`) member or the first member.
final activeMemberProvider = Provider<Member?>((ref) {
  final list = ref.watch(membersProvider).valueOrNull;
  if (list == null || list.isEmpty) return null;

  final selectedId = ref.watch(selectedMemberIdProvider);
  if (selectedId != null) {
    final match = list.where((m) => m.id == selectedId).firstOrNull;
    if (match != null) return match;
  }

  return list.where((m) => m.isSelf).firstOrNull ?? list.first;
});
