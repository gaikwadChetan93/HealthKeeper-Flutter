import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_dimens.dart';
import '../../app/theme/app_shadows.dart';
import '../../app/theme/app_typography.dart';

/// Clean white framed date/time picker field matching [AppTextField].
class AppDatePickerField extends StatelessWidget {
  final String label;
  final DateTime? value;
  final String? errorText;
  final bool required;
  final bool allowFuture;
  final bool allowPast;
  final bool includeTime;
  final DateTime? initialPickerDate;
  final bool startWithYear;
  final ValueChanged<DateTime?>? onChanged;

  const AppDatePickerField({
    super.key,
    required this.label,
    this.value,
    this.errorText,
    this.required = false,
    this.allowFuture = true,
    this.allowPast = true,
    this.includeTime = false,
    this.initialPickerDate,
    this.startWithYear = false,
    this.onChanged,
  });

  Future<void> _pickDate(BuildContext context) async {
    final now = DateTime.now();
    final firstDate = allowPast ? DateTime(1900) : now;
    final lastDate = allowFuture ? DateTime(2100) : now;

    final date = await showDatePicker(
      context: context,
      initialDate: value ?? initialPickerDate ?? now,
      initialDatePickerMode: startWithYear && value == null
          ? DatePickerMode.year
          : DatePickerMode.day,
      firstDate: firstDate,
      lastDate: lastDate,
    );

    if (date == null || !context.mounted) return;

    if (includeTime) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(value ?? now),
      );
      if (time != null) {
        onChanged?.call(DateTime(
          date.year,
          date.month,
          date.day,
          time.hour,
          time.minute,
        ));
      }
    } else {
      onChanged?.call(date);
    }
  }

  @override
  Widget build(BuildContext context) {
    final format = includeTime
        ? DateFormat('dd MMM yyyy, hh:mm a')
        : DateFormat('dd MMM yyyy');
    final hasError = errorText != null && errorText!.isNotEmpty;
    final display = value != null ? format.format(value!) : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimens.radiusTileS),
          child: InkWell(
            onTap: () => _pickDate(context),
            borderRadius: BorderRadius.circular(AppDimens.radiusTileS),
            child: Container(
              constraints: const BoxConstraints(minHeight: 58),
              padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppDimens.radiusTileS),
                border: Border.all(
                  color: hasError ? AppColors.error : AppColors.border,
                  width: hasError ? 1.6 : 1.0,
                ),
                boxShadow: AppShadows.subtle,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          required
                              ? '${label.toUpperCase()} *'
                              : label.toUpperCase(),
                          style: AppTypography.fieldLabel.copyWith(
                            color: hasError
                                ? AppColors.error
                                : AppColors.textMuted5,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          display ??
                              'Select ${includeTime ? "date & time" : "date"}',
                          style: AppTypography.cardTitle.copyWith(
                            fontSize: 15,
                            color: display != null
                                ? AppColors.ink
                                : AppColors.textFaint,
                            fontWeight: display != null
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 18,
                    color: AppColors.primary,
                  ),
                ],
              ),
            ),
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
