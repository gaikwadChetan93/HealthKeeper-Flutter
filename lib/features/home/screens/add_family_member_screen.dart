import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/route_constants.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/models/field_descriptor.dart';
import '../../../core/models/member.dart';
import '../../../core/state/api_providers.dart';
import '../../../core/widgets/app_date_picker_field.dart';
import '../../../core/widgets/app_dropdown_field.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/colored_avatar.dart';
import '../../../core/widgets/hk_card.dart';
import '../../../core/widgets/hk_primary_button.dart';
import '../../../core/widgets/load_error_view.dart';
import '../../../core/widgets/standard_app_header.dart';
import '../widgets/member_dialogs.dart';

/// Adds or edits a family member. With [creatingSelf] it is the one-time
/// "create your profile" step after first sign-in.
class AddFamilyMemberScreen extends ConsumerStatefulWidget {
  final String? memberId;
  final bool creatingSelf;

  const AddFamilyMemberScreen({
    super.key,
    this.memberId,
    this.creatingSelf = false,
  });

  @override
  ConsumerState<AddFamilyMemberScreen> createState() =>
      _AddFamilyMemberScreenState();
}

class _AddFamilyMemberScreenState extends ConsumerState<AddFamilyMemberScreen> {
  final _idempotencyKey = ApiClient.newIdempotencyKey();
  String _name = '';
  DateTime? _dob;
  String? _sex;
  String? _relation;
  bool _attested = false;
  bool _saving = false;
  Map<String, String> _errors = {};
  Member? _editing;

  bool get isEdit => widget.memberId != null;
  bool get _isSelf => widget.creatingSelf || _relation == 'self';

  @override
  void initState() {
    super.initState();
    if (widget.creatingSelf) _relation = 'self';
    if (isEdit) {
      _editing = ref.read(memberProvider(widget.memberId!));
      final m = _editing;
      if (m != null) {
        _name = m.name;
        _dob = m.dateOfBirth;
        _sex = m.sex;
        _relation = m.relation;
      }
    }
  }

  List<EnumOption> get _relationOptions =>
      widget.creatingSelf || _editing?.isSelf == true
          ? Member.relations.where((r) => r.value == 'self').toList()
          : Member.relations.where((r) => r.value != 'self').toList();

  void _update(String key, VoidCallback change) {
    setState(() {
      change();
      _errors = {..._errors}..remove(key);
    });
  }

  Future<void> _save() async {
    final errors = <String, String>{
      if (_name.trim().isEmpty) 'name': 'Name is required',
      if (_dob == null) 'date_of_birth': 'Date of birth is required',
      if (_relation == null) 'relation': 'Relation is required',
      if (!isEdit && !_isSelf && !_attested) 'attested': 'Please confirm',
    };
    setState(() => _errors = errors);
    if (errors.isNotEmpty) return;

    final body = <String, dynamic>{
      'name': _name.trim(),
      'date_of_birth': _dob!.toIso8601String().substring(0, 10),
      'sex': _sex,
      'relation': _relation,
    };
    setState(() => _saving = true);
    final members = ref.read(membersProvider.notifier);
    try {
      if (isEdit) {
        await members.edit(_editing!, body);
      } else {
        await members.create(
          {...body, 'attested': !_isSelf && _attested},
          idempotencyKey: _idempotencyKey,
        );
      }
      if (!mounted) return;
      if (widget.creatingSelf) return;
      showMessage(context, isEdit ? 'Member updated' : 'Member added');
      context.pop();
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _errors = e.fields);
      if (e.code == 'plan_limit') {
        showMemberLimitDialog(context, e.message);
      } else {
        showMessage(context, e.message);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    if (!await confirmDeleteMember(context, _editing!.name) || !mounted) return;
    try {
      await ref.read(membersProvider.notifier).remove(_editing!);
      if (mounted) context.go(Routes.home);
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.creatingSelf
        ? 'Your Profile'
        : (isEdit ? 'Edit Member' : 'Add Family Member');

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          StandardAppHeader(
            title: title,
            subtitle: widget.creatingSelf
                ? 'Step 2 of 2 · Personalise your vault'
                : null,
            onBack: widget.creatingSelf ? null : () => context.pop(),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppDimens.spacingL,
                AppDimens.spacingS,
                AppDimens.spacingL,
                AppDimens.spacingXXL,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.creatingSelf) ...[
                    HkCard(
                      color: AppColors.primarySoft,
                      borderColor: AppColors.primarySoftBorder,
                      showShadow: false,
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.person_outline_rounded,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Start with your own details. You can add family members next.',
                              style: AppTypography.bodySecondary.copyWith(
                                color: AppColors.primaryDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppDimens.spacingL),
                  ],
                  Center(
                    child: Column(
                      children: [
                        ColoredAvatar(
                          name: _name.trim().isEmpty ? '?' : _name,
                          size: 76,
                          active: _isSelf,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _name.trim().isEmpty
                              ? 'Profile Preview'
                              : _name.trim(),
                          style: AppTypography.cardTitle,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDimens.spacingXL),
                  ..._fields(),
                  const SizedBox(height: AppDimens.spacingXL),
                  HkPrimaryButton(
                    label: isEdit
                        ? 'Update Member'
                        : (widget.creatingSelf ? 'Continue' : 'Save Member'),
                    loading: _saving,
                    onPressed: _saving ? null : _save,
                  ),
                  if (isEdit && _editing?.isSelf == false) ...[
                    const SizedBox(height: AppDimens.spacingM),
                    HkPrimaryButton(
                      label: 'Delete Member',
                      destructive: true,
                      icon: Icons.delete_outline_rounded,
                      onPressed: _saving ? null : _delete,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _fields() => [
        AppTextField(
          label: 'Full Name',
          required: true,
          value: _name,
          placeholder: 'e.g. Priya Sharma',
          errorText: _errors['name'],
          onChanged: (v) => _update('name', () => _name = v),
        ),
        const SizedBox(height: AppDimens.spacingM),
        AppDatePickerField(
          label: 'Date of Birth',
          required: true,
          value: _dob,
          allowFuture: false,
          startWithYear: true,
          initialPickerDate: DateTime(DateTime.now().year - 30),
          errorText: _errors['date_of_birth'],
          onChanged: (v) => _update('date_of_birth', () => _dob = v),
        ),
        const SizedBox(height: AppDimens.spacingM),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AppDropdownField(
                label: 'Sex',
                value: _sex,
                options: Member.sexes,
                onChanged: (v) => setState(() => _sex = v),
              ),
            ),
            const SizedBox(width: AppDimens.spacingM),
            Expanded(
              child: AppDropdownField(
                label: 'Relation',
                required: true,
                value: _relation,
                errorText: _errors['relation'],
                options: _relationOptions,
                onChanged: (v) => _update('relation', () => _relation = v),
              ),
            ),
          ],
        ),
        if (!isEdit && !_isSelf) ...[
          const SizedBox(height: AppDimens.spacingL),
          HkCard(
            color: _attested ? AppColors.primarySoft : AppColors.surface,
            borderColor: _errors['attested'] != null
                ? AppColors.error
                : (_attested ? AppColors.primary : AppColors.border),
            showShadow: false,
            onTap: () => _update('attested', () => _attested = !_attested),
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Checkbox(
                      value: _attested,
                      activeColor: AppColors.primary,
                      onChanged: (v) =>
                          _update('attested', () => _attested = v ?? false),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Text(
                          'They are 18 or older and agreed to me keeping their health records.',
                          style: AppTypography.bodySecondary.copyWith(
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (_errors['attested'] != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 12, top: 4),
                    child: Text(
                      _errors['attested']!,
                      style: AppTypography.captionSmall.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ];
}
