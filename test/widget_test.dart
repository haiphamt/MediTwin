import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:mediadmin/main.dart';
import 'package:mediadmin/features/home/presentation/screens/main_shell_screen.dart';
import 'package:mediadmin/features/home/presentation/screens/home_dashboard_screen.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('vi_VN', null);
  });

  testWidgets('App loads and shows Bottom Navigation', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    
    // Wait for GoRouter to settle
    await tester.pumpAndSettle();

    // Verify that the Main Shell and Home Dashboard are rendered
    expect(find.byType(MainShellScreen), findsOneWidget);
    expect(find.byType(HomeDashboardScreen), findsOneWidget);
  });
}
