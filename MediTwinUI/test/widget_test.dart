import 'dart:async';

import 'package:meditwin/core/providers/user_provider.dart';
import 'package:meditwin/features/auth/presentation/screens/onboarding_screen.dart';
import 'package:meditwin/features/medicine/data/repositories/mock_medicine_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:meditwin/main.dart';
import 'package:meditwin/core/router/app_router.dart';
import 'package:meditwin/features/home/presentation/screens/main_shell_screen.dart';
import 'package:meditwin/features/home/presentation/screens/home_dashboard_screen.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('vi_VN', null);
  });

  setUp(() {
    initialAuthenticatedUser = const UserModel(
      id: 'qa-home',
      fullName: 'QA',
      avatarUrl: '',
    );
  });
  tearDown(() {
    initialAuthenticatedUser = null;
  });
  testWidgets('App renders while notification startup is unavailable', (
    WidgetTester tester,
  ) async {
    initialAuthenticatedUser = null;
    AppRouter.router.go('/splash');
    final startup = Completer<void>();
    await tester.pumpWidget(
      ProviderScope(
        child: MyApp(initializeNotifications: () => startup.future),
      ),
    );
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(startup.isCompleted, isFalse);
    expect(find.byType(OnboardingScreen), findsOneWidget);
    startup.completeError(StateError('Notification service unavailable'));
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('App loads and shows Bottom Navigation', (
    WidgetTester tester,
  ) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          medicineRepositoryProvider.overrideWithValue(
            MockMedicineRepositoryImpl(),
          ),
        ],
        child: const MyApp(),
      ),
    );

    // Let the splash screen timer run and navigate to onboarding to clear it
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    // Navigate directly to home
    AppRouter.router.go('/home');

    // Wait for GoRouter to settle and mock repository futures to complete
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // Verify that the Main Shell and Home Dashboard are rendered
    expect(find.byType(MainShellScreen), findsOneWidget);
    expect(find.byType(HomeDashboardScreen), findsOneWidget);
  });
}
