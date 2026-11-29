import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/route_constants.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_typography.dart';
import '../../../app/theme/vital_module_colors.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/config/module_registry.dart';
import '../../../core/models/domain_config.dart';
import '../../../core/models/field_descriptor.dart';
import '../../../core/models/record_item.dart';
import '../../../core/records/record_format.dart';
import '../../../core/state/api_providers.dart';
import '../../../core/widgets/active_member_bar.dart';
import '../../../core/widgets/hk_card.dart';
import '../../../core/widgets/hk_confirm_dialog.dart';
import '../../../core/widgets/load_error_view.dart';
import '../../../core/widgets/standard_app_header.dart';
import '../widgets/timeline_item.dart';

class GenericDetailScreen extends ConsumerWidget {
  final String moduleKey;
  final String recordId;

  const GenericDetailScreen({
    super.key,
    required this.moduleKey,
    required this.recordId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ModuleRegistry.getModuleByKey(moduleKey);
    if (config == null) {
      return Scaffold(body: Center(child: Text('Unknown module: $moduleKey')));
    }
    final record = ref.watch(recordProvider(recordId));
    final loaded = record.valueOrNull;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          StandardAppHeader(
            title: config.domainName,
            onBack: () => context.pop(),
            actions: [
              if (loaded != null) ...[
                IconButton(
                  tooltip: 'Edit record',
                  icon: const Icon(Icons.edit_outlined, color: AppColors.ink),
                  onPressed: () => context.push(
                    Routes.healthEdit(moduleKey, loaded.memberId, loaded.id),
                  ),
                ),
                IconButton(
                  tooltip: 'Delete record',
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.error,
                  ),
                  onPressed: () => _confirmDelete(context, ref, loaded),
                ),
              ],
            ],
          ),
          Expanded(
            child: record.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => LoadErrorView(
                error: e,
                onRetry: () => ref.invalidate(recordProvider(recordId)),
              ),
              data: (r) => _RecordDetails(config: config, record: r),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    RecordItem record,
  ) async {
    final ok = await showHkConfirmDialog(
      context,
      icon: Icons.delete_outline_rounded,
      title: 'Delete this record?',
      message:
          'It disappears from the app now and is removed from our servers within 30 days. '
          'This can’t be undone.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    try {
      await ref.read(recordActionsProvider).delete(record);
      if (!context.mounted) return;
      showMessage(context, 'Record deleted');
      context.pop();
    } on ApiException catch (e) {
      if (context.mounted) showMessage(context, e.message);
    }
  }
}

class _RecordDetails extends ConsumerWidget {
  final DomainConfig config;
  final RecordItem record;

  const _RecordDetails({required this.config, required this.record});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = VitalModuleColors.getColors(config.domainKey);
    final member = ref.watch(memberProvider(record.memberId));
    final members = ref.watch(membersProvider).valueOrNull ?? const [];
    final colorIndex =
        members.indexWhere((m) => m.id == record.memberId).clamp(0, 99);
    final shown = config.fields
        .where(
          (f) => f is! FileFieldDescriptor && record.payload[f.key] != null,
        )
        .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppDimens.spacingL,
        AppDimens.spacingS,
        AppDimens.spacingL,
        AppDimens.spacingXXL,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (member != null) ...[
            Align(
              alignment: Alignment.centerLeft,
              child: ActiveMemberContextPill(
                member: member,
                colorIndex: colorIndex,
              ),
            ),
            const SizedBox(height: AppDimens.spacingM),
          ],
          HkCard(
            large: true,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: colors.backgroundColor,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child:
                          Icon(config.icon, color: colors.iconTint, size: 25),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            RecordFormat.title(config, record),
                            style: AppTypography.detailTitle,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${config.domainName} · ${DateFormat('d MMM yyyy').format(record.recordDate)}',
                            style: AppTypography.caption,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                const Divider(),
                const SizedBox(height: 16),
                for (var i = 0; i < shown.length; i++)
                  TimelineItem(
                    label: shown[i].label,
                    value: RecordFormat.display(
                      shown[i],
                      record.payload[shown[i].key],
                    ),
                    isLast: i == shown.length - 1,
                  ),
                if (record.doctorId != null) ...[
                  const Divider(height: 24),
                  HkCard(
                    color: AppColors.blueSoft,
                    borderColor: const Color(0xFFBFDBFE),
                    showShadow: false,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    onTap: () => context.push(
                      Routes.doctorDetail(record.doctorId!),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.medical_services_outlined,
                          size: 20,
                          color: AppColors.blueAccent,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'View linked doctor profile & visits',
                            style: AppTypography.cardTitle.copyWith(
                              fontSize: 13.5,
                              color: AppColors.navy,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.blueAccent,
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 10),
                Text(
                  'Added ${DateFormat('dd MMM yyyy, hh:mm a').format(record.createdAt)}'
                  '${record.version > 1 ? ' · Updated ${DateFormat('dd MMM yyyy, hh:mm a').format(record.updatedAt)}' : ''}',
                  style: AppTypography.captionSmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
