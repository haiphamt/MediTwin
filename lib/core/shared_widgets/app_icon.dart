import 'package:flutter/material.dart';

/// A wrapper widget for icons.
/// Currently uses Material Icons.
/// Designed this way so it can be easily swapped out for SVG or custom icon fonts in the future.
class AppIcon extends StatelessWidget {
  final IconData icon;
  final double? size;
  final Color? color;

  const AppIcon(
    this.icon, {
    super.key,
    this.size = 24.0,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Icon(
      icon,
      size: size,
      color: color,
    );
  }
}
