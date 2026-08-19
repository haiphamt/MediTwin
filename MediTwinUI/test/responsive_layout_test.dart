import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:meditwin/features/auth/presentation/screens/onboarding_screen.dart';
import 'package:meditwin/features/auth/presentation/screens/login_screen.dart';
import 'package:meditwin/features/home/presentation/screens/home_dashboard_screen.dart';
import 'package:meditwin/features/health_profile/presentation/screens/health_screen.dart';
import 'package:meditwin/features/ai_assistant/presentation/screens/ai_assistant_screen.dart';

import 'helpers/responsive_test_helper.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('vi_VN', null);
  });

  group('Responsive Layout Testing - Zero Overflow Sweep', () {
    testWidgets('OnboardingScreen - responsive layout sweep', (WidgetTester tester) async {
      await ResponsiveTestHelper.runResponsiveSweep(
        tester: tester,
        builder: (context) => const ProviderScope(
          child: OnboardingScreen(),
        ),
      );
    });

    testWidgets('LoginScreen - responsive layout sweep', (WidgetTester tester) async {
      await ResponsiveTestHelper.runResponsiveSweep(
        tester: tester,
        builder: (context) => const ProviderScope(
          child: LoginScreen(),
        ),
      );
    });

    testWidgets('HomeDashboardScreen - responsive layout sweep', (WidgetTester tester) async {
      await ResponsiveTestHelper.runResponsiveSweep(
        tester: tester,
        builder: (context) => const ProviderScope(
          child: HomeDashboardScreen(),
        ),
      );
    });

    testWidgets('HealthScreen - responsive layout sweep', (WidgetTester tester) async {
      await ResponsiveTestHelper.runResponsiveSweep(
        tester: tester,
        builder: (context) => const ProviderScope(
          child: HealthScreen(),
        ),
      );
    });

    testWidgets('AiAssistantScreen - responsive layout sweep', (WidgetTester tester) async {
      await ResponsiveTestHelper.runResponsiveSweep(
        tester: tester,
        builder: (context) => const ProviderScope(
          child: AiAssistantScreen(),
        ),
      );
    });
  });
}
