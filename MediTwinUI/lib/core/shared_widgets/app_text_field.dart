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
  final bool isRequired;
  final bool readOnly;
  final VoidCallback? onTap;

  // Parameters for Unified Input System
  final List<Widget>? suffixIcons;
  final double? minHeight;
  final double? maxHeight;
  final bool isExpandable;
  final int? minLines;
  final TextInputAction? textInputAction;
  final void Function(String)? onSubmitted;
  final int? hintMaxLines;
  final double? borderRadius;
  final Color? fillColor;
  final Color? borderColor;
  final TextStyle? style;
  final TextStyle? hintStyle;
  final EdgeInsetsGeometry? contentPadding;

  const AppTextField({
    super.key,
    this.label = '',
    this.hintText,
    this.controller,
    this.validator,
    this.keyboardType,
    this.maxLines = 1,
    this.minLines,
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
    this.isRequired = false,
    this.readOnly = false,
    this.onTap,
    this.suffixIcons,
    this.minHeight,
    this.maxHeight,
    this.isExpandable = false,
    this.textInputAction,
    this.onSubmitted,
    this.hintMaxLines,
    this.borderRadius,
    this.fillColor,
    this.borderColor,
    this.style,
    this.hintStyle,
    this.contentPadding,
  });

  @override
  Widget build(BuildContext context) {
    final double computedBorderRadius = borderRadius ?? 12; // Softer default
    final BorderSide computedBorderSide = borderColor != null
        ? BorderSide(color: borderColor!, width: 1.5)
        : const BorderSide(color: AppColors.border, width: 1.0);

    // Refined borders: featherlight default, clear focus ring
    final OutlineInputBorder defaultBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(computedBorderRadius),
      borderSide: computedBorderSide,
    );

    final OutlineInputBorder focusedBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(computedBorderRadius),
      borderSide: BorderSide(
        color: borderColor ?? AppColors.borderFocus,
        width: 1.8,
      ),
    );

    final OutlineInputBorder errorBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(computedBorderRadius),
      borderSide: const BorderSide(color: AppColors.error, width: 1.0),
    );

    final bool isMultiline =
        isExpandable || (maxLines != null && maxLines! > 1);
    final String displayLabel = '$label${isRequired ? ' *' : ''}';

    Widget inputField = TextFormField(
      controller: controller,
      initialValue: initialValue,
      textAlign: textAlign,
      obscureText: obscureText,
      enabled: enabled,
      readOnly: readOnly,
      onTap: onTap,
      autovalidateMode: autovalidateMode,
      focusNode: focusNode,
      onEditingComplete: onEditingComplete,
      style: style ?? AppTypography.textTheme.bodyLarge,
      textAlignVertical: isMultiline
          ? TextAlignVertical.top
          : TextAlignVertical.center,
      decoration: InputDecoration(
        labelText: (label.isNotEmpty && floatingLabel) ? displayLabel : null,
        hintText: hintText,
        hintMaxLines: hintMaxLines ?? (isMultiline ? 3 : 1),
        hintStyle:
            hintStyle ??
            AppTypography.textTheme.bodyMedium?.copyWith(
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
            (suffixIcon != null &&
                (suffixIcons == null || suffixIcons!.isEmpty))
            ? IconTheme(
                data: const IconThemeData(
                  color: AppColors.textSecondary,
                  size: 20,
                ),
                child: suffixIcon!,
              )
            : null,
        filled: true,
        fillColor:
            fillColor ?? (enabled ? AppColors.surface : AppColors.background),
        border: defaultBorder,
        enabledBorder: defaultBorder,
        focusedBorder: focusedBorder,
        errorBorder: errorBorder,
        focusedErrorBorder: errorBorder.copyWith(
          borderSide: const BorderSide(color: AppColors.error, width: 2),
        ),
        disabledBorder: defaultBorder.copyWith(
          borderSide: BorderSide(
            color: AppColors.border.withValues(alpha: 0.5),
          ),
        ),
        contentPadding:
            contentPadding ??
            (isMultiline
                ? const EdgeInsets.fromLTRB(12, 10, 12, 10)
                : EdgeInsets.only(
                    left: prefixIcon != null ? 10 : 12,
                    right: (suffixIcons != null && suffixIcons!.isNotEmpty)
                        ? 60
                        : 12,
                    top: 10,
                    bottom: 10,
                  )),
        isDense: true,
        alignLabelWithHint: isMultiline,
      ),
      keyboardType: isMultiline ? TextInputType.multiline : keyboardType,
      validator: validator,
      maxLines: isExpandable ? null : maxLines,
      minLines:
          minLines ?? (isExpandable ? 3 : (isMultiline ? (maxLines ?? 3) : 1)),
      onChanged: onChanged,
      onFieldSubmitted: onSubmitted,
      textInputAction: textInputAction,
    );

    if (isExpandable) {
      inputField = ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: minHeight ?? 76,
          maxHeight: maxHeight ?? 140,
        ),
        child: inputField,
      );
    }

    if (suffixIcons != null && suffixIcons!.isNotEmpty) {
      inputField = Stack(
        alignment: Alignment.bottomRight,
        children: [
          inputField,
          Positioned(
            right: 8,
            bottom: 8,
            child: Row(mainAxisSize: MainAxisSize.min, children: suffixIcons!),
          ),
        ],
      );
    }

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
        inputField,
      ],
    );
  }
}
