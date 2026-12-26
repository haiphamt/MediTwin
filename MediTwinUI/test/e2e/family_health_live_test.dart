import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/io_client.dart';
import 'package:meditwin/core/auth/auth_session.dart';
import 'package:meditwin/features/family/data/repositories/remote_family_repository.dart';
import 'package:meditwin/features/family/presentation/providers/family_provider.dart';
import 'package:meditwin/features/family/presentation/screens/family_detail_screen.dart';
import 'package:meditwin/features/family/presentation/screens/family_list_screen.dart';
import 'package:meditwin/features/family/presentation/screens/shared_medicine_cabinet_screen.dart';
import 'package:meditwin/features/health_profile/data/repositories/remote_health_repository.dart';
import 'package:meditwin/features/health_profile/domain/models/lab_result_model.dart';
import 'package:meditwin/features/health_profile/domain/models/vaccine_model.dart';
import 'package:meditwin/features/health_profile/presentation/providers/health_records_provider.dart';
import 'package:meditwin/features/health_profile/presentation/screens/lab_results_screen.dart';
import 'package:meditwin/l10n/app_localizations.dart';
import 'package:uuid/uuid.dart';

class _LiveHttpClient extends HttpOverrides {}

void main() {
  const baseUrl = String.fromEnvironment('AISC26_E2E_API');
  const uuid = Uuid();

  testWidgets('family and lab screens load and save over real HTTP at 320dp', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 620));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final transport = IOClient(_LiveHttpClient().createHttpClient(null));
    final session = AuthSession(baseUrl: baseUrl, client: transport);
    addTearDown(session.dispose);
    final family = RemoteFamilyRepository(session: session);
    final health = RemoteHealthRepository(session: session);
    await tester.runAsync(() async {
      await session.register(
        'QA Giao diện',
        'ui-${uuid.v4()}@example.invalid',
        'Synthetic-QA-only-123!',
        role: 'patient',
      );
      await health.addLabResult(
        LabResultModel(
          id: uuid.v4(),
          title: 'Xét nghiệm giao diện QA',
          date: DateTime(2026, 12, 20),
          summary: 'Dữ liệu thật từ QA',
          status: 'Chưa phân loại',
        ),
      );
    });

    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const FamilyListScreen()),
        GoRoute(
          path: '/family-detail/:id',
          builder: (_, state) =>
              FamilyDetailScreen(familyId: state.pathParameters['id']!),
        ),
        GoRoute(
          path: '/shared-cabinet',
          builder: (_, state) => SharedMedicineCabinetScreen(
            familyId: state.uri.queryParameters['familyId']!,
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          familyRepositoryProvider.overrideWithValue(family),
          healthRecordsRepositoryProvider.overrideWithValue(health),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );

    Future<void> visible(Finder target) async {
      for (var attempt = 0; attempt < 50; attempt++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 30)),
        );
        await tester.pump(const Duration(milliseconds: 50));
        if (target.evaluate().isNotEmpty) return;
      }
      expect(target, findsOneWidget);
    }

    await visible(find.text('Tạo nhóm'));
    await tester.tap(find.text('Tạo nhóm'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).first,
      'Gia đình giao diện QA',
    );
    await tester.tap(find.text('Xác nhận'));
    await visible(find.text('Tủ thuốc chung'));
    await tester.tap(find.text('Tủ thuốc chung'));
    await visible(find.text('Thêm thuốc'));
    await tester.tap(find.text('Thêm thuốc'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).first,
      'Thuốc từ giao diện QA',
    );
    await tester.tap(find.text('Xác nhận'));
    await visible(find.text('Thuốc từ giao diện QA'));

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    final container = ProviderContainer(
      overrides: [healthRecordsRepositoryProvider.overrideWithValue(health)],
    );
    addTearDown(container.dispose);
    await tester.runAsync(() => container.read(labResultsProvider.future));
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: LabResultsScreen(onSwitchView: (_) {}),
        ),
      ),
    );
    await visible(find.text('Xét nghiệm giao diện QA'));
    await tester.tap(find.text('Xét nghiệm giao diện QA'));
    await tester.pumpAndSettle();
    expect(find.text('Dữ liệu thật từ QA'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    transport.close();
    await tester.pump();
  }, skip: baseUrl.isEmpty);

  test(
    'family and health repositories use real JWT and isolated PostgreSQL data',
    () async {
      final alice = AuthSession(
        baseUrl: baseUrl,
        client: IOClient(_LiveHttpClient().createHttpClient(null)),
      );
      final bob = AuthSession(
        baseUrl: baseUrl,
        client: IOClient(_LiveHttpClient().createHttpClient(null)),
      );
      addTearDown(alice.dispose);
      addTearDown(bob.dispose);
      final ownerEmail = 'owner-${uuid.v4()}@example.invalid';
      final memberEmail = 'member-${uuid.v4()}@example.invalid';
      const password = 'Synthetic-QA-only-123!';
      await alice.register('QA Quản lý', ownerEmail, password, role: 'patient');
      await bob.register(
        'QA Thành viên',
        memberEmail,
        password,
        role: 'patient',
      );
      final ownerFamilies = RemoteFamilyRepository(session: alice);
      final memberFamilies = RemoteFamilyRepository(session: bob);
      final ownerHealth = RemoteHealthRepository(session: alice);
      final memberHealth = RemoteHealthRepository(session: bob);
      final notFound = throwsA(
        isA<SessionException>().having((e) => e.statusCode, 'status', 404),
      );
      final forbidden = throwsA(
        isA<SessionException>().having((e) => e.statusCode, 'status', 403),
      );

      expect(await ownerFamilies.getFamilies(), isEmpty);
      final family = await ownerFamilies.createFamily('Gia đình QA');
      expect(family.canManage, isTrue);
      expect((await ownerFamilies.getFamilies()).single.id, family.id);
      await expectLater(memberFamilies.getItems(family.id), notFound);
      final code = await ownerFamilies.inviteMember(family.id, memberEmail);
      await expectLater(ownerFamilies.acceptInvitation(code), notFound);
      expect(
        await memberFamilies.acceptInvitation(code.toLowerCase()),
        family.id,
      );
      expect(await memberFamilies.acceptInvitation(code), family.id);
      expect((await memberFamilies.getFamilies()).single.canManage, isFalse);
      final members = await ownerFamilies.getMembers(family.id);
      expect(
        members.map((member) => member.name),
        containsAll(['QA Quản lý', 'QA Thành viên']),
      );
      await expectLater(
        memberFamilies.inviteMember(family.id, ownerEmail),
        forbidden,
      );

      expect(await ownerFamilies.getItems(family.id), isEmpty);
      await ownerFamilies.addItem(family.id, 'Thuốc QA', 'viên', 5);
      final item = (await memberFamilies.getItems(family.id)).single;
      await memberFamilies.editItem(
        family.id,
        item.id,
        'Thuốc QA đã đổi tên',
        item.unit,
      );
      await memberFamilies.adjustItem(family.id, item.id, -2);
      await expectLater(
        memberFamilies.adjustItem(family.id, item.id, -4),
        throwsA(
          isA<SessionException>().having((e) => e.statusCode, 'status', 422),
        ),
      );
      expect((await ownerFamilies.getItems(family.id)).single.quantity, 3);
      final history = await ownerFamilies.getHistory(family.id, item.id);
      expect(history.map((row) => row.delta), [-2, 5]);
      expect(history.map((row) => row.actor), ['QA Thành viên', 'QA Quản lý']);
      await memberFamilies.deleteItem(family.id, item.id);
      expect(await ownerFamilies.getItems(family.id), isEmpty);

      final profile = await ownerHealth.getProfile();
      expect(profile.height, 0);
      final saved = await ownerHealth.updateProfile(
        profile.copyWith(
          height: 165.5,
          weight: 56.25,
          bloodType: 'O+',
          allergies: ['Dị ứng QA'],
          conditions: ['Bệnh nền QA'],
        ),
      );
      expect(saved.height, 165.5);
      expect((await ownerHealth.getProfile()).conditions, ['Bệnh nền QA']);
      expect((await memberHealth.getProfile()).allergies, isEmpty);
      await ownerHealth.updateProfile(saved.copyWith(allergies: []));
      expect((await ownerHealth.getProfile()).allergies, isEmpty);

      final vaccine = VaccineModel(
        id: uuid.v4(),
        name: 'Mũi tiêm QA',
        date: DateTime(2027, 1, 8),
        dose: 'Mũi 1',
        isScheduled: true,
        location: 'Cơ sở QA',
        reactions: 'Ghi chú thử nghiệm',
      );
      final lab = LabResultModel(
        id: uuid.v4(),
        title: 'Xét nghiệm QA',
        date: DateTime(2026, 12, 20),
        summary: 'Kết quả nhập tay',
        status: 'Chưa phân loại',
        doctorName: 'Bác sĩ QA',
        labCenter: 'Phòng xét nghiệm QA',
      );
      await ownerHealth.addVaccine(vaccine);
      await ownerHealth.addVaccine(vaccine);
      await ownerHealth.addLabResult(lab);
      final persistedVaccine = (await ownerHealth.getVaccines()).single;
      expect(persistedVaccine.reactions, vaccine.reactions);
      expect(persistedVaccine.date, vaccine.date);
      final persistedLab = (await ownerHealth.getLabResults()).single;
      expect(persistedLab.labCenter, lab.labCenter);
      expect(persistedLab.status, 'Chưa phân loại');
      expect(await memberHealth.getVaccines(), isEmpty);
      expect(await memberHealth.getLabResults(), isEmpty);
      await expectLater(memberHealth.deleteVaccine(vaccine.id), notFound);
      await expectLater(memberHealth.deleteLabResult(lab.id), notFound);
      await ownerHealth.deleteVaccine(vaccine.id);
      await ownerHealth.deleteLabResult(lab.id);
      expect(await ownerHealth.getVaccines(), isEmpty);
      expect(await ownerHealth.getLabResults(), isEmpty);

      await ownerFamilies.removeMember(
        family.id,
        members.singleWhere((member) => !member.isMe).id,
      );
      await expectLater(memberFamilies.getMembers(family.id), notFound);
      await expectLater(memberFamilies.acceptInvitation(code), notFound);
      final secondCode = await ownerFamilies.inviteMember(
        family.id,
        memberEmail,
      );
      await memberFamilies.acceptInvitation(secondCode);
      await memberFamilies.leaveFamily(family.id);
      expect(await memberFamilies.getFamilies(), isEmpty);
      await ownerFamilies.deleteFamily(family.id);
      expect(await ownerFamilies.getFamilies(), isEmpty);
    },
    skip: baseUrl.isEmpty
        ? 'Requires AISC26_E2E_API pointing to a disposable backend'
        : false,
  );
}
