import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/route_constants.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_shadows.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/models/doctor.dart';
import '../../../core/state/doctor_providers.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/hk_confirm_dialog.dart';
import '../../../core/widgets/hk_primary_button.dart';
import '../../../core/widgets/load_error_view.dart';
import '../../../core/widgets/standard_app_header.dart';

/// Add or edit a doctor.
class AddDoctorScreen extends ConsumerStatefulWidget {
  final String? doctorId;

  const AddDoctorScreen({super.key, this.doctorId});

  @override
  ConsumerState<AddDoctorScreen> createState() => _AddDoctorScreenState();
}

class _AddDoctorScreenState extends ConsumerState<AddDoctorScreen> {
  late final Doctor? _editing = widget.doctorId == null
      ? null
      : ref.read(doctorProvider(widget.doctorId!));
  late String _name = _editing?.name ?? '';
  late String _speciality = _editing?.speciality ?? '';
  late String _phone = _editing?.phone ?? '';
  late String _clinic = _editing?.clinic ?? '';
  late String _notes = _editing?.notes ?? '';
  Map<String, String> _errors = {};
  bool _saving = false;

  bool get isEdit => widget.doctorId != null;

  Future<void> _save() async {
    if (_name.trim().isEmpty) {
      return setState(() => _errors = {'name': 'Name is required'});
    }
    final body = {
      'name': _name.trim(),
      'speciality': _speciality.trim().isEmpty ? null : _speciality.trim(),
      'phone': _phone.trim().isEmpty ? null : _phone.trim(),
      'clinic': _clinic.trim().isEmpty ? null : _clinic.trim(),
      'notes': _notes.trim().isEmpty ? null : _notes.trim(),
    };
    setState(() => _saving = true);
    final doctors = ref.read(doctorsProvider.notifier);
    try {
      if (_editing != null) {
        await doctors.edit(_editing, body);
      } else {
        await doctors.create(body);
      }
      if (!mounted) return;
      showMessage(context, isEdit ? 'Doctor updated' : 'Doctor added');
      context.pop();
    } on ApiException catch (e) {
      setState(() => _errors = e.fields);
      if (mounted) showMessage(context, e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final ok = await showHkConfirmDialog(
      context,
      icon: Icons.person_remove_outlined,
      title: 'Remove ${_editing!.name}?',
      message:
          'Records keep the doctor’s name, but won’t be linked to this doctor any more.',
      confirmLabel: 'Remove',
      destructive: true,
    );
    if (!ok) return;
    await ref.read(doctorsProvider.notifier).remove(_editing);
    if (!mounted) return;
    // Back to the doctors list the person came from (edit -> profile -> list), so
    // it keeps its back button; open it fresh only if it isn't in the history.
    final router = GoRouter.of(context);
    while (router.canPop() &&
        router.routerDelegate.currentConfiguration.uri.path != Routes.doctors) {
      router.pop();
    }
    if (router.routerDelegate.currentConfiguration.uri.path != Routes.doctors) {
      router.push(Routes.doctors);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          StandardAppHeader(
            title: isEdit ? 'Edit Doctor' : 'Add Doctor',
            onBack: () => context.pop(),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppDimens.spacingL,
                AppDimens.spacingS,
                AppDimens.spacingL,
                AppDimens.spacingXXL,
              ),
              children: [
                AppTextField(
                  label: 'Name',
                  required: true,
                  value: _name,
                  placeholder: 'e.g. Dr. Anita Desai',
                  errorText: _errors['name'],
                  onChanged: (v) => setState(() {
                    _name = v;
                    _errors = {..._errors}..remove('name');
                  }),
                ),
                const SizedBox(height: AppDimens.spacingM),
                Container(
                  padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppDimens.radiusTileS),
                    border: Border.all(color: AppColors.border),
                    boxShadow: AppShadows.subtle,
                  ),
                  child: Autocomplete<String>(
                    initialValue: TextEditingValue(text: _speciality),
                    optionsBuilder: (v) => Doctor.specialities.where(
                      (s) =>
                          s.toLowerCase().contains(v.text.trim().toLowerCase()),
                    ),
                    onSelected: (s) => _speciality = s,
                    fieldViewBuilder: (_, controller, focus, __) => TextField(
                      controller: controller,
                      focusNode: focus,
                      style: AppTypography.cardTitle.copyWith(fontSize: 15),
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        filled: false,
                        labelText: 'SPECIALITY',
                        floatingLabelBehavior: FloatingLabelBehavior.always,
                        labelStyle: AppTypography.fieldLabel,
                        floatingLabelStyle: AppTypography.fieldLabel,
                        hintText: 'e.g. Cardiologist',
                        hintStyle: AppTypography.cardTitle.copyWith(
                          color: AppColors.textFaint,
                          fontWeight: FontWeight.w400,
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        isDense: true,
                        contentPadding:
                            const EdgeInsets.only(top: 5, bottom: 2),
                      ),
                      onChanged: (v) => _speciality = v,
                    ),
                  ),
                ),
                const SizedBox(height: AppDimens.spacingM),
                AppTextField(
                  label: 'Phone',
                  value: _phone,
                  placeholder: 'e.g. +91 98765 43210',
                  keyboardType: TextInputType.phone,
                  errorText: _errors['phone'],
                  onChanged: (v) => _phone = v,
                ),
                const SizedBox(height: AppDimens.spacingM),
                AppTextField(
                  label: 'Clinic / Hospital',
                  value: _clinic,
                  placeholder: 'e.g. City Heart Clinic',
                  onChanged: (v) => _clinic = v,
                ),
                const SizedBox(height: AppDimens.spacingM),
                AppTextField(
                  label: 'Notes',
                  value: _notes,
                  multiline: true,
                  placeholder: 'Consultation hours, floor, or reminders',
                  onChanged: (v) => _notes = v,
                ),
                const SizedBox(height: AppDimens.spacingXL),
                HkPrimaryButton(
                  label: isEdit ? 'Update Doctor' : 'Save Doctor',
                  loading: _saving,
                  onPressed: _saving ? null : _save,
                ),
                if (_editing != null) ...[
                  const SizedBox(height: AppDimens.spacingM),
                  HkPrimaryButton(
                    label: 'Remove Doctor',
                    destructive: true,
                    icon: Icons.delete_outline_rounded,
                    onPressed: _saving ? null : _delete,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
