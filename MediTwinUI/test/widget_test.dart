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

  testWidgets('App loads and shows Bottom Navigation', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    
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
