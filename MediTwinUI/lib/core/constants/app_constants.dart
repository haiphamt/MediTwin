class AppConstants {
  // Spacing
  static const double grid = 8.0;
  static const double padding = 24.0; // Larger default padding
  static const double spacingSection = 32.0; // More space between sections

  // Radius (Squircle-like)
  static const double radiusCard = 28.0;
  static const double radiusButton = 100.0;
  static const double radiusChip = 24.0;
  static const double radiusBottomSheet = 36.0;

  // Touch Target
  static const double minTouchTarget = 48.0;

  // Elevation (We use 0 for default material elevation)
  static const double elevationNone = 0.0;
  static const double elevationFab =
      0.0; // Removed FAB shadow to rely on custom shadow
  static const double elevationDialog = 0.0;

  // Animation Duration
  static const Duration durationAnimationShort = Duration(milliseconds: 300);
}
