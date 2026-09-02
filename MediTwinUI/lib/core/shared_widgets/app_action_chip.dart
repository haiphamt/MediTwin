import 'package:flutter/material.dart';

class AppActionChip extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final IconData? avatarIcon;

  const AppActionChip({
    super.key,
    required this.label,
    required this.onPressed,
    this.avatarIcon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ActionChip(
      avatar: avatarIcon != null ? Icon(avatarIcon, size: 18) : null,
      label: Text(label),
      onPressed: onPressed,
      backgroundColor: theme.colorScheme.primaryContainer.withValues(
        alpha: 0.5,
      ),
      labelStyle: TextStyle(
        color: theme.colorScheme.onPrimaryContainer,
        fontWeight: FontWeight.bold,
      ),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    );
  }
}
