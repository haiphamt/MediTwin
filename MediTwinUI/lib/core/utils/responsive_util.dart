import 'package:flutter/material.dart';

extension ResponsiveContext on BuildContext {
  /// Gets the screen size.
  Size get screenSize => MediaQuery.sizeOf(this);

  /// Gets the screen width.
  double get screenWidth => screenSize.width;

  /// Gets the screen height.
  double get screenHeight => screenSize.height;

  /// Returns true if the device is a mobile phone (width < 650)
  bool get isMobile => screenWidth < 650;

  /// Returns true if the device is a tablet (width >= 650)
  bool get isTablet => screenWidth >= 650;

  /// Returns true if the device is in portrait mode
  bool get isPortrait => MediaQuery.orientationOf(this) == Orientation.portrait;

  /// Returns true if the device is in landscape mode
  bool get isLandscape =>
      MediaQuery.orientationOf(this) == Orientation.landscape;

  /// Gets the safe area padding (for notches, dynamic island, system bars)
  EdgeInsets get safeAreaPadding => MediaQuery.paddingOf(this);
}
