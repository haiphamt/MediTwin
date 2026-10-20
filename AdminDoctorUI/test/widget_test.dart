import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:meditwin/main.dart';
import 'package:meditwin/core/auth/auth_session.dart';
import 'package:meditwin/features/auth/presentation/screens/login_screen.dart';
import 'package:meditwin/features/auth/presentation/screens/register_screen.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });
  setUp(authSession.clear);
  tearDown(authSession.clear);
  for (final width in [320.0, 414.0]) {
    testWidgets('Doctor startup and registration at ${width}dp', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(Size(width, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const ProviderScope(child: MediTwinApp()));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
      final register = find.text('Đăng ký tài khoản Bác sĩ');
      await tester.ensureVisible(register);
      await tester.tap(register);
      await tester.pumpAndSettle();
      expect(find.byType(RegisterScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
