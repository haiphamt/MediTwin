import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

class AppTextField extends StatelessWidget {
  final String label;
  final String? hintText;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final int? maxLines;
  final void Function(String)? onChanged;
  final String? initialValue;
  final TextAlign textAlign;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final bool enabled;
  final AutovalidateMode? autovalidateMode;
  final FocusNode? focusNode;
  final VoidCallback? onEditingComplete;
  final bool floatingLabel;

  const AppTextField({
    super.key,
    this.label = '',
    this.hintText,
    this.controller,
    this.validator,
    this.keyboardType,
    this.maxLines = 1,
    this.onChanged,
    this.initialValue,
    this.textAlign = TextAlign.start,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.enabled = true,
    this.autovalidateMode,
    this.focusNode,
    this.onEditingComplete,
    this.floatingLabel = false,
  });

  @override
  Widget build(BuildContext context) {
    // Customizing the border for Premium Look
    final OutlineInputBorder defaultBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: AppColors.border, width: 1),
    );
    
    final OutlineInputBorder focusedBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: AppColors.primary, width: 2),
    );
    
    final OutlineInputBorder errorBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: AppColors.error, width: 1),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty && !floatingLabel) ...[
          Text(
            label,
            style: AppTypography.textTheme.titleSmall?.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
        ],
        TextFormField(
          controller: controller,
          initialValue: initialValue,
          textAlign: textAlign,
          obscureText: obscureText,
          enabled: enabled,
          autovalidateMode: autovalidateMode,
          focusNode: focusNode,
          onEditingComplete: onEditingComplete,
          style: AppTypography.textTheme.bodyLarge,
          decoration: InputDecoration(
            labelText: (label.isNotEmpty && floatingLabel) ? label : null,
            hintText: hintText,
            hintStyle: AppTypography.textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary.withValues(alpha: 0.6),
            ),
            prefixIcon: prefixIcon != null ? IconTheme(
              data: const IconThemeData(color: AppColors.textSecondary, size: 24),
              child: prefixIcon!,
            ) : null,
            suffixIcon: suffixIcon != null ? IconTheme(
              data: const IconThemeData(color: AppColors.textSecondary, size: 24),
              child: suffixIcon!,
            ) : null,
            filled: true,
            fillColor: enabled ? AppColors.surface : AppColors.background,
            border: defaultBorder,
            enabledBorder: defaultBorder,
            focusedBorder: focusedBorder,
            errorBorder: errorBorder,
            focusedErrorBorder: errorBorder.copyWith(borderSide: const BorderSide(color: AppColors.error, width: 2)),
            disabledBorder: defaultBorder.copyWith(borderSide: BorderSide(color: AppColors.border.withValues(alpha: 0.5))),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16), // Ensures > 48dp height
          ),
          keyboardType: keyboardType,
          validator: validator,
          maxLines: maxLines,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
