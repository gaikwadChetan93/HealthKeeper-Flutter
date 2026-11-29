import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/route_constants.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/config/module_registry.dart';
import '../../../core/models/domain_config.dart';
import '../../../core/records/record_format.dart';
import '../../../core/state/doctor_providers.dart';
import '../../../core/widgets/colored_avatar.dart';
import '../../../core/widgets/generic_record_card.dart';
import '../../../core/widgets/hk_card.dart';
import '../../../core/widgets/hk_chip.dart';
import '../../../core/widgets/hk_primary_button.dart';
import '../../../core/widgets/hk_section_header.dart';
import '../../../core/widgets/load_error_view.dart';
import '../../../core/widgets/standard_app_header.dart';
import '../widgets/doctor_card.dart';

/// One doctor: contact details, and every linked visit, appointment, and
/// prescription across the family.
class DoctorDetailScreen extends ConsumerStatefulWidget {
  final String doctorId;

  const DoctorDetailScreen({super.key, required this.doctorId});

  @override
  ConsumerState<DoctorDetailScreen> createState() => _DoctorDetailScreenState();
}

class _DoctorDetailScreenState extends ConsumerState<DoctorDetailScreen> {
  String? _member;

  @override
  Widget build(BuildContext context) {
    final doctor = ref.watch(doctorProvider(widget.doctorId));
    final history = ref.watch(doctorRecordsProvider(widget.doctorId));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          StandardAppHeader(
            title: 'Doctor Profile',
            onBack: () => context.pop(),
            actions: [
              if (doctor != null)
                IconButton(
                  tooltip: 'Edit doctor',
                  icon: const Icon(Icons.edit_outlined, color: AppColors.ink),
                  onPressed: () => context.push(Routes.editDoctor(doctor.id)),
                ),
            ],
          ),
          if (doctor == null)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 32),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppDimens.spacingL,
                      4,
                      AppDimens.spacingL,
                      AppDimens.spacingL,
                    ),
                    child: HkCard(
                      large: true,
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              ColoredAvatar(
                                name: doctor.name.replaceFirst(
                                  RegExp(r'^dr\.?\s*', caseSensitive: false),
                                  '',
                                ),
                                size: 56,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      doctor.name,
                                      style: AppTypography.detailTitle,
                                    ),
                                    if (doctor.subtitle.isNotEmpty) ...[
                                      const SizedBox(height: 3),
                                      Text(
                                        doctor.subtitle,
                                        style: AppTypography.bodySecondary,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (doctor.notes != null &&
                              doctor.notes!.isNotEmpty) ...[
                            const SizedBox(height: 14),
                            Text(doctor.notes!, style: AppTypography.body),
                          ],
                          if (doctor.phone != null) ...[
                            const SizedBox(height: 18),
                            HkPrimaryButton(
                              label: 'Call ${doctor.phone}',
                              icon: Icons.phone_outlined,
                              onPressed: () => callDoctor(context, doctor),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  ...history.when(
                    loading: () => [
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                    ],
                    error: (e, _) => [
                      LoadErrorView(
                        error: e,
                        onRetry: () => ref.invalidate(doctorRecordsProvider),
                      ),
                    ],
                    data: (items) => _history(context, items, doctor.name),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  String _detail(DomainConfig config, DoctorRecord i, String doctorName) {
    final title = RecordFormat.title(config, i.record);
    return [
      i.memberName,
      if (title != doctorName && title != config.domainName) title,
      RecordFormat.subtitle(config, i.record),
    ].whereType<String>().where((s) => s.isNotEmpty).join(' · ');
  }

  List<Widget> _history(
    BuildContext context,
    List<DoctorRecord> items,
    String doctorName,
  ) {
    final members = {for (final i in items) i.memberName}.toList()..sort();
    final shown = _member == null
        ? items
        : items.where((i) => i.memberName == _member).toList();
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(
          AppDimens.spacingL,
          4,
          AppDimens.spacingL,
          8,
        ),
        child: HkSectionHeader(
          title: 'Linked records',
          trailingText: items.isEmpty ? null : '${shown.length} total',
        ),
      ),
      if (items.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppDimens.spacingL),
          child: HkCard(
            showShadow: false,
            padding: const EdgeInsets.all(16),
            child: Text(
              'Nothing linked yet. When you add a visit, appointment or prescription, '
              'pick this doctor in the doctor field and it will show here.',
              style: AppTypography.bodySecondary,
            ),
          ),
        ),
      if (members.length > 1)
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppDimens.spacingL,
            0,
            AppDimens.spacingL,
            10,
          ),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              HkChip(
                label: 'Everyone',
                selected: _member == null,
                onTap: () => setState(() => _member = null),
              ),
              for (final m in members)
                HkChip(
                  label: m,
                  selected: _member == m,
                  onTap: () => setState(() => _member = m),
                ),
            ],
          ),
        ),
      for (final i in shown)
        if (ModuleRegistry.getModuleByKey(i.record.module) case final config?)
          GenericRecordCard(
            title: config.domainName,
            subtitle: _detail(config, i, doctorName),
            date: i.record.recordDate,
            icon: config.icon,
            moduleKey: i.record.module,
            onTap: () => context.push(
              Routes.healthDetail(i.record.module, i.record.id),
            ),
          ),
    ];
  }
}
