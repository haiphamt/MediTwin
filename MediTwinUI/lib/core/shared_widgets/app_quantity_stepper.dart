import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Standard pill-shaped quantity stepper matching MediTwin design system.
class AppQuantityStepper extends StatelessWidget {
  final int value;
  final ValueChanged<int>? onChanged;
  final int min;
  final int max;
  final VoidCallback? onTapValue;
  final bool isError;
  final double minWidth;

  const AppQuantityStepper({
    super.key,
    required this.value,
    this.onChanged,
    this.min = 0,
    this.max = 999,
    this.onTapValue,
    this.isError = false,
    this.minWidth = 28,
  });

  bool get canDecrement => value > min && onChanged != null;
  bool get canIncrement => value < max && onChanged != null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(100),
        border: Border.all(
          color: isError
              ? AppColors.error
              : AppColors.border.withValues(alpha: 0.8),
          width: 1.0,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Minus button
          GestureDetector(
            onTap: canDecrement ? () => onChanged!(value - 1) : null,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 7, 6, 7),
              child: Icon(
                Icons.remove_rounded,
                size: 16,
                color: canDecrement
                    ? AppColors.textPrimary
                    : AppColors.textSecondary.withValues(alpha: 0.3),
              ),
            ),
          ),
          // Value display
          GestureDetector(
            onTap: onTapValue,
            behavior: HitTestBehavior.opaque,
            child: Container(
              constraints: BoxConstraints(minWidth: minWidth),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                '$value',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: isError ? AppColors.error : AppColors.textPrimary,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          // Plus button
          GestureDetector(
            onTap: canIncrement ? () => onChanged!(value + 1) : null,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(6, 7, 12, 7),
              child: Icon(
                Icons.add_rounded,
                size: 16,
                color: canIncrement
                    ? AppColors.primary
                    : AppColors.textSecondary.withValues(alpha: 0.3),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
