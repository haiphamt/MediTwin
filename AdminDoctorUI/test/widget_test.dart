import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meditwin/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  testWidgets('Onboarding welcome screen smoke test', (
    WidgetTester tester,
  ) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ProviderScope(child: MediTwinApp()));
    await tester.pumpAndSettle();

    // Verify that onboarding welcome screen renders successfully and displays subtitle.
    expect(find.textContaining('Theo dõi sức khỏe bệnh nhân'), findsOneWidget);
    expect(find.text('Bắt đầu ngay'), findsOneWidget);
    expect(find.text('Đăng nhập'), findsOneWidget);

    // Tap the 'Bắt đầu ngay' button and trigger a frame.
    await tester.tap(find.text('Bắt đầu ngay'));
    await tester.pumpAndSettle();

    // Verify that we transitioned to the onboarding features screen (displays 'Bỏ qua').
    expect(find.text('Bỏ qua'), findsOneWidget);
  });
}
