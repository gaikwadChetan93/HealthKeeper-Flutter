import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_dimens.dart';
import '../../app/theme/app_shadows.dart';
import '../../app/theme/app_typography.dart';

/// Clean white framed text input with uppercase clinical label and error border.
class AppTextField extends StatefulWidget {
  final String label;
  final String? value;
  final String? errorText;
  final String? placeholder;
  final bool required;
  final bool multiline;
  final TextInputType? keyboardType;
  final Widget? suffixIcon;

  /// Shown after the typed value, e.g. a unit ("mmHg").
  final String? suffixText;
  final bool readOnly;

  /// Hides what is typed and keeps it out of keyboard suggestions (passwords).
  final bool obscureText;

  /// Off for values that aren't words, such as usernames.
  final bool autocorrect;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;

  const AppTextField({
    super.key,
    required this.label,
    this.value,
    this.errorText,
    this.placeholder,
    this.required = false,
    this.multiline = false,
    this.keyboardType,
    this.suffixIcon,
    this.suffixText,
    this.readOnly = false,
    this.obscureText = false,
    this.autocorrect = true,
    this.onTap,
    this.onChanged,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final hasError = widget.errorText != null && widget.errorText!.isNotEmpty;
    final borderColor = hasError
        ? AppColors.error
        : (_focused ? AppColors.primary : AppColors.border);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppDimens.radiusTileS),
            border: Border.all(
              color: borderColor,
              width: _focused || hasError ? 1.6 : 1.0,
            ),
            boxShadow: AppShadows.subtle,
          ),
          child: Focus(
            onFocusChange: (f) {
              if (mounted) setState(() => _focused = f);
            },
            child: TextFormField(
              initialValue: widget.value,
              style:
                  AppTypography.cardTitle.copyWith(fontSize: 15, height: 1.4),
              decoration: InputDecoration(
                filled: false,
                labelText: widget.required
                    ? '${widget.label.toUpperCase()} *'
                    : widget.label.toUpperCase(),
                floatingLabelBehavior: FloatingLabelBehavior.always,
                labelStyle: AppTypography.fieldLabel.copyWith(
                  color: hasError
                      ? AppColors.error
                      : (_focused ? AppColors.primary : AppColors.textMuted5),
                ),
                floatingLabelStyle: AppTypography.fieldLabel.copyWith(
                  color: hasError
                      ? AppColors.error
                      : (_focused ? AppColors.primary : AppColors.textMuted5),
                ),
                hintText: widget.placeholder,
                hintStyle: AppTypography.cardTitle.copyWith(
                  color: AppColors.textFaint,
                  fontWeight: FontWeight.w400,
                ),
                suffixIcon: widget.suffixIcon,
                suffixText: widget.suffixText,
                alignLabelWithHint: widget.multiline,
                suffixIconConstraints: const BoxConstraints(
                  minWidth: 28,
                  minHeight: 28,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.only(top: 5, bottom: 2),
              ),
              keyboardType: widget.multiline
                  ? TextInputType.multiline
                  : widget.keyboardType,
              maxLines: widget.multiline ? 3 : 1,
              readOnly: widget.readOnly,
              obscureText: widget.obscureText,
              autocorrect: widget.autocorrect && !widget.obscureText,
              enableSuggestions: widget.autocorrect && !widget.obscureText,
              onTap: widget.onTap,
              onChanged: widget.onChanged,
            ),
          ),
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(left: 6, top: 5),
            child: Text(
              widget.errorText!,
              style:
                  AppTypography.captionSmall.copyWith(color: AppColors.error),
            ),
          ),
      ],
    );
  }
}
