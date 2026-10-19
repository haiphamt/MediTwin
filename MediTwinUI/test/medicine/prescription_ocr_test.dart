import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image_picker/image_picker.dart';
import 'package:meditwin/core/auth/auth_session.dart';
import 'package:meditwin/core/router/app_router.dart';
import 'package:meditwin/features/auth/presentation/screens/login_screen.dart';
import 'package:meditwin/features/medicine/data/prescription_ocr_repository.dart';
import 'package:meditwin/features/medicine/presentation/screens/add_medicine_screen.dart';
import 'package:meditwin/features/medicine/presentation/screens/add_prescription_screen.dart';
import 'package:meditwin/l10n/app_localizations.dart';

final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+aWQ0AAAAASUVORK5CYII=',
);
final _reading = <String, dynamic>{
  'doctor_name': 'Dr. F. Gomez',
  'prescribed_on': '2024-12-16',
  'medications': [
    {'name': 'Ibuprofen', 'strength': '5mg', 'directions': 'Take twice daily'},
  ],
};

class _Image extends XFile {
  _Image() : super('toa.png');
  @override
  Future<Uint8List> readAsBytes() async => _png;
}

class _Ocr extends PrescriptionOcrRepository {
  bool cancel = true, fail = false;
  @override
  Future<XFile?> pickImage() async => cancel ? null : _Image();
  @override
  Future<PrescriptionReading> scan(Uint8List bytes) async {
    if (fail) {
      throw const SessionException('Không kết nối được dịch vụ nhận dạng.');
    }
    return PrescriptionReading(_reading);
  }
}

void main() {
  testWidgets(
    'direct prescription route requires login and retains family context',
    (tester) async {
      authSession.clear();
      AppRouter.router.go('/add-prescription');
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(
            locale: const Locale('vi'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            routerConfig: AppRouter.router,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      authSession.user = {
        'id': 'ocr-route-patient',
        'role': 'patient',
        'display_name': 'Patient',
      };
      authSession.accessToken = 'route-test-token';
      AppRouter.router.go('/add-prescription', extra: {'familyId': 'family-a'});
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<AddPrescriptionScreen>(find.byType(AddPrescriptionScreen))
            .familyId,
        'family-a',
      );
      AppRouter.router.push(
        '/add-medicine',
        extra: {'familyId': 'family-a', 'isForPrescription': true},
      );
      await tester.pumpAndSettle();
      final medicineScreen = tester.widget<AddMedicineScreen>(
        find.byType(AddMedicineScreen),
      );
      expect(medicineScreen.familyId, 'family-a');
      expect(medicineScreen.isAddingToPrescription, isTrue);
      AppRouter.router.pop();
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      expect(
        AppRouter.router.routeInformationProvider.value.uri.path,
        '/community',
      );
      await tester.pumpWidget(const SizedBox.shrink());
      authSession.clear();
      AppRouter.router.go('/login');
      expect(tester.takeException(), isNull);
    },
  );

  test(
    'OCR sends selected bytes with authentication and leaves unknown values empty',
    () async {
      var calls = 0;
      final session = AuthSession(
        baseUrl: 'http://test',
        client: MockClient((request) async {
          calls++;
          expect(request.url.path, '/api/v1/assistant/prescription-ocr');
          expect(request.headers['Authorization'], 'Bearer test-token');
          final payload = jsonDecode(request.body) as Map;
          expect(payload['image_mime_type'], 'image/png');
          expect(base64Decode(payload['image_data'] as String), _png);
          return http.Response(jsonEncode(_reading), 200);
        }),
      )..accessToken = 'test-token';
      addTearDown(session.dispose);
      final repository = PrescriptionOcrRepository(session: session);
      final result = await repository.scan(_png);
      expect(result.title, isNull);
      expect(result.diagnosis, isNull);
      expect(result.medicines.single.name, 'Ibuprofen 5mg');
      expect(result.medicines.single.quantity, isNull);
      expect(result.medicines.single.dosage, isNull);
      expect(result.medicines.single.reminderTimes, isNull);
      await expectLater(
        repository.scan(Uint8List.fromList([1, 2, 3])),
        throwsA(isA<SessionException>()),
      );
      expect(calls, 1);
    },
  );

  testWidgets(
    'OCR cancellation and failure preserve draft; confirmed reading fills real fields at 320dp',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 700);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repository = _Ocr();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [prescriptionOcrProvider.overrideWithValue(repository)],
          child: MaterialApp(
            locale: const Locale('vi'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: const AddPrescriptionScreen(familyId: 'family-a'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final title = find.byType(TextFormField).first;
      await tester.enterText(title, 'Nội dung đang nhập');
      final scan = find.text('Quét tài liệu / OCR');
      await tester.ensureVisible(scan);
      await tester.tap(scan);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Nội dung đang nhập'), findsOneWidget);
      repository.cancel = false;
      await tester.tap(scan);
      await tester.pumpAndSettle();
      expect(find.text('Kiểm tra kết quả OCR'), findsOneWidget);
      await tester.tap(find.text('Hủy'));
      await tester.pumpAndSettle();
      expect(find.text('Nội dung đang nhập'), findsOneWidget);
      repository.fail = true;
      await tester.tap(scan);
      await tester.pumpAndSettle();
      expect(
        find.text('Không kết nối được dịch vụ nhận dạng.'),
        findsOneWidget,
      );
      expect(find.text('Nội dung đang nhập'), findsOneWidget);
      repository.fail = false;
      await tester.tap(scan);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Xác nhận và điền'));
      await tester.pumpAndSettle();
      expect(find.text('Dr. F. Gomez'), findsOneWidget);
      expect(find.text('16/12/2024'), findsOneWidget);
      expect(find.text('Nội dung đang nhập'), findsNothing);
      expect(find.text('Khám cảm cúm mùa'), findsNothing);
      final edit = find.byTooltip('Sửa thuốc đã nhận dạng');
      await tester.ensureVisible(edit);
      await tester.tap(edit);
      await tester.pumpAndSettle();
      expect(find.text('Ibuprofen 5mg'), findsWidgets);
      expect(find.text('Take twice daily'), findsWidgets);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Hủy'));
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
