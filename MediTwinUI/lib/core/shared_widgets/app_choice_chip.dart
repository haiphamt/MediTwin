import 'package:flutter/material.dart';

enum AppChoiceChipStyle { solid, tinted }

class AppChoiceChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final ValueChanged<bool> onSelected;
  final IconData? avatarIcon;
  final bool showCheckmark;
  final AppChoiceChipStyle chipStyle;

  const AppChoiceChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onSelected,
    this.avatarIcon,
    this.showCheckmark = false,
    this.chipStyle = AppChoiceChipStyle.tinted,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final selectedBackgroundColor = chipStyle == AppChoiceChipStyle.solid
        ? theme.colorScheme.primary
        : theme.colorScheme.primaryContainer;

    final selectedTextColor = chipStyle == AppChoiceChipStyle.solid
        ? theme.colorScheme.onPrimary
        : theme.colorScheme.onPrimaryContainer;

    return ChoiceChip(
      avatar: avatarIcon != null
          ? Icon(
              avatarIcon,
              size: 18,
              color: isSelected
                  ? selectedTextColor
                  : theme.colorScheme.onSurface,
            )
          : null,
      label: Text(label),
      selected: isSelected,
      onSelected: onSelected,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: theme.colorScheme.onSurface.withValues(alpha: 0.04),
      selectedColor: selectedBackgroundColor,
      checkmarkColor: selectedTextColor,
      labelStyle: TextStyle(
        color: isSelected ? selectedTextColor : theme.colorScheme.onSurface,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
      showCheckmark: showCheckmark,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      side: BorderSide.none,
    );
  }
}
