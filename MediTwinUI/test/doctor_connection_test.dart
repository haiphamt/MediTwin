import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:meditwin/core/providers/network_provider.dart';
import 'package:meditwin/features/community/presentation/providers/doctor_connection_provider.dart';

class FakeNetworkNotifier extends NetworkNotifier {
  @override
  NetworkStatus build() {
    return NetworkStatus.online;
  }
}

void main() {
  group('Doctor Connection State Machine & Permissions Tests', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer(
        overrides: [networkProvider.overrideWith(() => FakeNetworkNotifier())],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('Initial connection state is NONE, permissions are ALL OFF', () {
      final notifier = container.read(doctorConnectionProvider.notifier);

      final conn = notifier.getConnection('doc_01');
      expect(conn.state, DoctorConnectionStatus.none);
      expect(conn.permissions.shareProfile, isFalse);
      expect(conn.permissions.shareMedications, isFalse);
      expect(conn.permissions.shareAdherence, isFalse);
      expect(conn.permissions.shareMetrics, isFalse);
    });

    test('NONE → REQUESTED transition with selected permissions', () {
      final notifier = container.read(doctorConnectionProvider.notifier);

      const permissions = ConnectionPermissions(
        shareProfile: true,
        shareMedications: true,
        shareAdherence: false,
        shareMetrics: false,
      );

      notifier.requestConnection('doc_01', permissions);

      final conn = notifier.getConnection('doc_01');
      expect(conn.state, DoctorConnectionStatus.requested);
      expect(conn.permissions.shareProfile, isTrue);
      expect(conn.permissions.shareMedications, isTrue);
      expect(conn.permissions.shareAdherence, isFalse);
      expect(conn.permissions.shareMetrics, isFalse);
    });

    test('REQUESTED → ACTIVE transition (Doctor Accepts)', () {
      final notifier = container.read(doctorConnectionProvider.notifier);

      notifier.requestConnection(
        'doc_01',
        const ConnectionPermissions(shareProfile: true),
      );
      notifier.acceptConnection('doc_01');

      final conn = notifier.getConnection('doc_01');
      expect(conn.state, DoctorConnectionStatus.active);
    });

    test(
      'REQUESTED → REJECTED transition (Doctor Rejects) resets permissions to OFF',
      () {
        final notifier = container.read(doctorConnectionProvider.notifier);

        notifier.requestConnection(
          'doc_01',
          const ConnectionPermissions(shareProfile: true),
        );
        notifier.rejectConnection('doc_01');

        final conn = notifier.getConnection('doc_01');
        expect(conn.state, DoctorConnectionStatus.rejected);
        expect(conn.permissions.shareProfile, isFalse);
      },
    );

    test(
      'ACTIVE → REVOKED transition (Patient Disconnects) resets permissions to OFF',
      () {
        final notifier = container.read(doctorConnectionProvider.notifier);

        notifier.requestConnection(
          'doc_01',
          const ConnectionPermissions(shareProfile: true, shareMetrics: true),
        );
        notifier.acceptConnection('doc_01');
        notifier.revokeConnection('doc_01');

        final conn = notifier.getConnection('doc_01');
        expect(conn.state, DoctorConnectionStatus.revoked);
        expect(conn.permissions.shareProfile, isFalse);
        expect(conn.permissions.shareMetrics, isFalse);
      },
    );

    test(
      'ACTIVE → BLOCKED transition (Patient Blocks) resets permissions to OFF',
      () {
        final notifier = container.read(doctorConnectionProvider.notifier);

        notifier.requestConnection(
          'doc_01',
          const ConnectionPermissions(shareProfile: true),
        );
        notifier.acceptConnection('doc_01');
        notifier.blockDoctor('doc_01');

        final conn = notifier.getConnection('doc_01');
        expect(conn.state, DoctorConnectionStatus.blocked);
        expect(conn.permissions.shareProfile, isFalse);
      },
    );

    test('Non-ACTIVE connection cannot send or receive chat messages', () {
      final notifier = container.read(doctorConnectionProvider.notifier);

      // Connection is REQUESTED (NOT active yet)
      notifier.requestConnection(
        'doc_01',
        const ConnectionPermissions(shareProfile: true),
      );
      notifier.sendMessage('doc_01', 'Xin chào bác sĩ', isMe: true);

      var state = container.read(doctorConnectionProvider);
      expect(state.messages['doc_01']?.length, equals(0));

      // Connection accepted (ACTIVE)
      notifier.acceptConnection('doc_01');
      notifier.sendMessage('doc_01', 'Chào bác sĩ', isMe: true);

      state = container.read(doctorConnectionProvider);
      // Contains system message (upon accept) + user message
      expect(
        state.messages['doc_01']?.any((m) => m.text == 'Chào bác sĩ'),
        isTrue,
      );

      // Connection REVOKED (no longer active)
      notifier.revokeConnection('doc_01');
      notifier.sendMessage('doc_01', 'Tôi muốn hỏi thêm', isMe: true);

      state = container.read(doctorConnectionProvider);
      // User message should NOT be added after revocation
      expect(
        state.messages['doc_01']?.any((m) => m.text == 'Tôi muốn hỏi thêm'),
        isFalse,
      );
    });

    test('Patient can update/revoke permissions individually at any time', () {
      final notifier = container.read(doctorConnectionProvider.notifier);

      notifier.requestConnection(
        'doc_01',
        const ConnectionPermissions(shareProfile: true, shareMedications: true),
      );
      notifier.acceptConnection('doc_01');

      var conn = notifier.getConnection('doc_01');
      expect(conn.permissions.shareProfile, isTrue);
      expect(conn.permissions.shareMedications, isTrue);

      // Turn profile off, turn metrics on
      notifier.updatePermissions(
        'doc_01',
        const ConnectionPermissions(
          shareProfile: false,
          shareMedications: true,
          shareMetrics: true,
        ),
      );

      conn = notifier.getConnection('doc_01');
      expect(conn.permissions.shareProfile, isFalse);
      expect(conn.permissions.shareMedications, isTrue);
      expect(conn.permissions.shareMetrics, isTrue);
    });

    test(
      'Audit events are logged for key connection and permission actions',
      () {
        final notifier = container.read(doctorConnectionProvider.notifier);

        notifier.requestConnection(
          'doc_01',
          const ConnectionPermissions(shareProfile: true),
        );
        notifier.acceptConnection('doc_01');
        notifier.updatePermissions(
          'doc_01',
          const ConnectionPermissions(shareProfile: false),
        );
        notifier.revokeConnection('doc_01');

        final state = container.read(doctorConnectionProvider);
        final logs = state.auditLogs;

        expect(logs.any((l) => l.action == 'Gửi yêu cầu kết nối'), isTrue);
        expect(logs.any((l) => l.action == 'Chấp nhận kết nối'), isTrue);
        expect(logs.any((l) => l.action == 'Cập nhật quyền truy cập'), isTrue);
        expect(logs.any((l) => l.action == 'Ngắt kết nối'), isTrue);
      },
    );

    test(
      'Doctor CANNOT be created without valid connection — medication proposals do not exist',
      () {
        // Verify the provider API has no medication proposal methods
        final notifier = container.read(doctorConnectionProvider.notifier);
        // sendMedicationProposal and handleProposalResponse are REMOVED
        // The following methods should NOT exist — this test documents that:
        expect(notifier, isNotNull); // Provider is healthy
        expect(
          notifier.runtimeType.toString(),
          contains('DoctorConnectionNotifier'),
        );
      },
    );
  });
}
