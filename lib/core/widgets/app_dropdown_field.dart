import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_dimens.dart';
import '../../app/theme/app_shadows.dart';
import '../../app/theme/app_typography.dart';
import '../models/field_descriptor.dart';

/// Clean white framed dropdown selector matching [AppTextField].
class AppDropdownField extends StatelessWidget {
  final String label;
  final String? value;
  final String? errorText;
  final bool required;
  final List<EnumOption> options;
  final ValueChanged<String?>? onChanged;

  const AppDropdownField({
    super.key,
    required this.label,
    this.value,
    this.errorText,
    this.required = false,
    required this.options,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null && errorText!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimens.radiusTileS),
            border: Border.all(
              color: hasError ? AppColors.error : AppColors.border,
              width: hasError ? 1.6 : 1.0,
            ),
            boxShadow: AppShadows.subtle,
          ),
          child: DropdownButtonFormField<String>(
            initialValue: value,
            style: AppTypography.cardTitle.copyWith(fontSize: 15, height: 1.4),
            icon: const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 20,
              color: AppColors.textMuted,
            ),
            decoration: InputDecoration(
              filled: false,
              labelText:
                  required ? '${label.toUpperCase()} *' : label.toUpperCase(),
              floatingLabelBehavior: FloatingLabelBehavior.always,
              labelStyle: AppTypography.fieldLabel.copyWith(
                color: hasError ? AppColors.error : AppColors.textMuted5,
              ),
              floatingLabelStyle: AppTypography.fieldLabel.copyWith(
                color: hasError ? AppColors.error : AppColors.textMuted5,
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedErrorBorder: InputBorder.none,
              isDense: true,
              contentPadding: const EdgeInsets.only(top: 5, bottom: 2),
            ),
            items: options
                .map((opt) => DropdownMenuItem(
                      value: opt.value,
                      child: Text(opt.displayName),
                    ))
                .toList(),
            onChanged: onChanged,
            isExpanded: true,
          ),
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(left: 6, top: 5),
            child: Text(
              errorText!,
              style:
                  AppTypography.captionSmall.copyWith(color: AppColors.error),
            ),
          ),
      ],
    );
  }
}
