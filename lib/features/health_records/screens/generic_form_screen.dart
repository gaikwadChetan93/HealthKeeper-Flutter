import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/config/module_registry.dart';
import '../../../core/models/domain_config.dart';
import '../../../core/models/record_item.dart';
import '../../../core/records/doctor_fields.dart';
import '../../../core/records/record_format.dart';
import '../../../core/state/api_providers.dart';
import '../../../core/state/form_state_notifier.dart';
import '../../../core/widgets/active_member_bar.dart';
import '../../../core/widgets/hk_card.dart';
import '../../../core/widgets/hk_primary_button.dart';
import '../../../core/widgets/load_error_view.dart';
import '../../../core/widgets/standard_app_header.dart';
import '../widgets/record_form_fields.dart';

/// Adds a record, or edits one when [recordId] is given.
class GenericFormScreen extends ConsumerWidget {
  final String moduleKey;
  final String memberId;
  final String? recordId;

  const GenericFormScreen({
    super.key,
    required this.moduleKey,
    required this.memberId,
    this.recordId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ModuleRegistry.getModuleByKey(moduleKey);
    if (config == null) {
      return Scaffold(body: Center(child: Text('Unknown module: $moduleKey')));
    }
    final title = recordId != null
        ? 'Edit ${config.domainName}'
        : 'Add ${config.domainName}';
    final Widget body;
    if (recordId == null) {
      body = _RecordForm(config: config, memberId: memberId);
    } else {
      body = ref.watch(recordProvider(recordId!)).when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => LoadErrorView(
              error: e,
              onRetry: () => ref.invalidate(recordProvider(recordId!)),
            ),
            data: (r) => _RecordForm(
              key: ValueKey('${r.id}-${r.version}'),
              config: config,
              memberId: memberId,
              existing: r,
            ),
          );
    }
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          StandardAppHeader(title: title, onBack: () => context.pop()),
          Expanded(child: body),
        ],
      ),
    );
  }
}

class _RecordForm extends ConsumerStatefulWidget {
  final DomainConfig config;
  final String memberId;
  final RecordItem? existing;

  const _RecordForm({
    super.key,
    required this.config,
    required this.memberId,
    this.existing,
  });

  @override
  ConsumerState<_RecordForm> createState() => _RecordFormState();
}

class _RecordFormState extends ConsumerState<_RecordForm> {
  final _idempotencyKey = ApiClient.newIdempotencyKey();
  bool _showAdvanced = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    Future.microtask(() {
      final form = ref.read(formStateProvider.notifier);
      form.clearForm();
      if (existing != null) {
        form.prefillForm({
          ...RecordFormat.toForm(widget.config, existing.payload),
          doctorIdKey: existing.doctorId,
        });
      }
    });
  }

  Future<void> _save() async {
    final notifier = ref.read(formStateProvider.notifier);
    if (!notifier.validate(widget.config.fields)) return;
    final hasDoctorField = doctorFields.containsKey(widget.config.domainKey);
    final doctorId = hasDoctorField
        ? ref.read(formStateProvider).formData[doctorIdKey] as String?
        : null;
    final payload = RecordFormat.toPayload(
      widget.config,
      ref.read(formStateProvider).formData,
    );
    notifier.setSubmitting(true);
    final actions = ref.read(recordActionsProvider);
    try {
      if (widget.existing == null) {
        await actions.create(
          widget.memberId,
          widget.config.domainKey,
          payload,
          idempotencyKey: _idempotencyKey,
          doctorId: doctorId,
        );
      } else {
        await actions.update(
          widget.existing!,
          payload,
          linkDoctor: hasDoctorField,
          doctorId: doctorId,
        );
      }
      if (!mounted) return;
      showMessage(
        context,
        widget.existing == null ? 'Record saved' : 'Record updated',
      );
      context.pop();
    } on ApiException catch (e) {
      if (!mounted) return;
      notifier.setErrors(e.formFieldErrors);
      final advancedKeys =
          widget.config.fields.where((f) => f.isAdvanced).map((f) => f.key);
      if (e.formFieldErrors.keys.any(advancedKeys.contains)) {
        setState(() => _showAdvanced = true);
      }
      showMessage(
        context,
        e.isConflict
            ? 'This record was changed on another device. Go back and open it again.'
            : e.message,
      );
    } finally {
      if (mounted) notifier.setSubmitting(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(formStateProvider);
    final member = ref.watch(memberProvider(widget.memberId));
    final members = ref.watch(membersProvider).valueOrNull ?? const [];
    final colorIndex =
        members.indexWhere((m) => m.id == widget.memberId).clamp(0, 99);
    final fields = widget.config.fields;
    final primary = fields.where((f) => !f.isAdvanced).toList();
    final advanced = fields.where((f) => f.isAdvanced).toList();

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
            const SizedBox(height: AppDimens.spacingL),
          ],
          RecordFormFields(
            moduleKey: widget.config.domainKey,
            fields: primary,
          ),
          if (advanced.isNotEmpty) ...[
            const SizedBox(height: AppDimens.spacingS),
            HkCard(
              showShadow: false,
              color: AppColors.surfaceMuted,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              onTap: () => setState(() => _showAdvanced = !_showAdvanced),
              child: Row(
                children: [
                  Icon(
                    _showAdvanced
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    size: 20,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _showAdvanced
                          ? 'Hide additional details'
                          : 'Add more details (${advanced.length} optional fields)',
                      style: AppTypography.button.copyWith(
                        color: AppColors.primary,
                        fontSize: 13.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (_showAdvanced) ...[
              const SizedBox(height: AppDimens.spacingL),
              RecordFormFields(
                moduleKey: widget.config.domainKey,
                fields: advanced,
              ),
            ],
          ],
          const SizedBox(height: AppDimens.spacingXL),
          HkPrimaryButton(
            label: widget.existing != null ? 'Update Record' : 'Save Record',
            loading: formState.isSubmitting,
            onPressed: formState.isSubmitting ? null : _save,
          ),
        ],
      ),
    );
  }
}
