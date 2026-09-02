import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// A form field component for pickers (Date, Time, Dropdown, Bottom Sheet triggers)
/// that shares the EXACT same visual language, padding, border radius, background,
/// and typography as [AppTextField].
class AppPickerField extends StatelessWidget {
  final String label;
  final String value;
  final String? hintText;
  final VoidCallback onTap;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool isRequired;
  final bool enabled;
  final double? borderRadius;
  final Color? fillColor;
  final Color? borderColor;
  final bool floatingLabel;

  const AppPickerField({
    super.key,
    required this.label,
    required this.value,
    this.hintText,
    required this.onTap,
    this.prefixIcon,
    this.suffixIcon,
    this.isRequired = false,
    this.enabled = true,
    this.borderRadius,
    this.fillColor,
    this.borderColor,
    this.floatingLabel = true,
  });

  @override
  Widget build(BuildContext context) {
    final double computedBorderRadius = borderRadius ?? 10;
    final BorderSide computedBorderSide = borderColor != null
        ? BorderSide(color: borderColor!, width: 1.5)
        : const BorderSide(color: AppColors.border, width: 1);

    final String displayLabel = '$label${isRequired ? ' *' : ''}';
    final bool hasValue = value.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label.isNotEmpty && !floatingLabel) ...[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  label,
                  style: AppTypography.textTheme.titleSmall?.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (isRequired)
                const Text(
                  ' *',
                  style: TextStyle(
                    color: AppColors.error,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(computedBorderRadius),
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: (label.isNotEmpty && floatingLabel)
                  ? displayLabel
                  : null,
              hintText: hintText,
              hintStyle: AppTypography.textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary.withValues(alpha: 0.6),
              ),
              prefixIcon: prefixIcon != null
                  ? IconTheme(
                      data: const IconThemeData(
                        color: AppColors.textSecondary,
                        size: 20,
                      ),
                      child: prefixIcon!,
                    )
                  : null,
              suffixIcon:
                  suffixIcon ??
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: AppColors.textSecondary,
                    size: 20,
                  ),
              filled: true,
              fillColor:
                  fillColor ??
                  (enabled ? AppColors.surface : AppColors.background),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(computedBorderRadius),
                borderSide: computedBorderSide,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(computedBorderRadius),
                borderSide: computedBorderSide,
              ),
              contentPadding: EdgeInsets.only(
                left: prefixIcon != null ? 10 : 12,
                right: 12,
                top: 10,
                bottom: 10,
              ),
              isDense: true,
            ),
            isEmpty: !hasValue && (hintText == null || hintText!.isEmpty),
            child: Text(
              hasValue ? value : (hintText ?? ''),
              style: hasValue
                  ? (AppTypography.textTheme.bodyLarge?.copyWith(
                      color: enabled
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                    ))
                  : (AppTypography.textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary.withValues(alpha: 0.6),
                    )),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
    );
  }
}
