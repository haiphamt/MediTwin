import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meditwin/l10n/app_localizations.dart';

/// Helper class to run responsive and layout tests in Flutter widget tests.
///
/// It scans representative breakpoints, orientations, text scales, and themes (light/dark)
/// to provide meaningful coverage without causing memory leaks or OOM.
class ResponsiveTestHelper {
  /// Representative responsive breakpoints.
  static const List<double> widths = [
    320, // Small mobile
    375, // Standard mobile
    768, // Tablet
    1440, // Desktop
  ];

  /// Get a standard screen height proportional to width to prevent unrealistic aspect ratios.
  static double getDefaultHeight(double width) {
    if (width <= 412) return width * 1.8; // Mobile portrait
    if (width <= 768) return width * 1.33; // Tablet portrait
    return width * 0.56; // Desktop/Laptop (16:9)
  }

  /// Runs a comprehensive responsive sweep for a given widget tree.
  /// Collects all layout exceptions and displays them at the end of the test.
  static Future<void> runResponsiveSweep({
    required WidgetTester tester,
    required Widget Function(BuildContext context) builder,
    List<double> testWidths = widths,
    List<double> textScales = const [1.0, 1.5, 2.0],
    List<Orientation> orientations = const [
      Orientation.portrait,
      Orientation.landscape,
    ],
    List<Brightness> brightnesses = const [Brightness.light, Brightness.dark],
  }) async {
    final List<String> failures = [];

    // Capture layout rendering errors (overflow, BoxConstraints, etc.)
    final originalOnError = FlutterError.onError;
    FlutterError.onError = (FlutterErrorDetails details) {
      final message = details.toString();
      if (message.contains('overflowed') ||
          message.contains('BoxConstraints') ||
          message.contains('Viewport') ||
          message.contains('infinite size') ||
          message.contains('Layout')) {
        failures.add(message);
      }
    };

    try {
      for (final width in testWidths) {
        for (final orientation in orientations) {
          for (final scale in textScales) {
            for (final brightness in brightnesses) {
              double finalWidth = width;
              double finalHeight = getDefaultHeight(width);

              // Swap width and height for landscape orientation
              if (orientation == Orientation.landscape) {
                finalWidth = finalHeight;
                finalHeight = width;
              }

              // Set surface size
              final size = Size(finalWidth, finalHeight);
              await tester.binding.setSurfaceSize(size);

              // Handle physical size mapping based on device pixel ratio
              const double pixelRatio = 3.0;
              tester.view.physicalSize = Size(
                finalWidth * pixelRatio,
                finalHeight * pixelRatio,
              );
              tester.view.devicePixelRatio = pixelRatio;

              // Pump the widget wrapped in custom MediaQuery, Theme context, and single root ProviderScope
              await tester.pumpWidget(
                ProviderScope(
                  child: MaterialApp(
                    localizationsDelegates:
                        AppLocalizations.localizationsDelegates,
                    supportedLocales: AppLocalizations.supportedLocales,
                    theme: ThemeData(
                      brightness: brightness,
                      useMaterial3: true,
                    ),
                    debugShowCheckedModeBanner: false,
                    home: Builder(
                      builder: (context) {
                        final mediaQuery = MediaQuery.of(context);
                        return MediaQuery(
                          data: mediaQuery.copyWith(
                            size: size,
                            platformBrightness: brightness,
                            textScaler: TextScaler.linear(scale),
                          ),
                          child: builder(context),
                        );
                      },
                    ),
                  ),
                ),
              );

              // Allow animations and micro-tasks to settle
              await tester.pumpAndSettle();

              if (failures.isNotEmpty) {
                final lastError = failures.removeLast();
                failures.add(
                  'Cấu hình lỗi: [Width: $width, Orientation: ${orientation.name}, Text Scale: $scale, Theme: ${brightness.name}]\n'
                  'Lỗi cụ thể:\n$lastError\n',
                );
              }
            }
          }
        }
      }
    } finally {
      // Restore Flutter default error handler
      FlutterError.onError = originalOnError;

      // Clean up tester viewport settings
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      await tester.binding.setSurfaceSize(null);
    }

    // Fail test with summary report if there were layout exceptions
    if (failures.isNotEmpty) {
      throw TestFailure(
        'Hệ thống phát hiện lỗi layout/overflow khi kiểm thử Responsive:\n\n'
        '${failures.join("\n----------------------------------------\n")}',
      );
    }
  }
}
