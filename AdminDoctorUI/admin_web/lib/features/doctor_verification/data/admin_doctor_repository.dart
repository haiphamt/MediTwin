import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';

// Models
class AdminDoctor {
  final String verificationId;
  final String userId;
  final String fullName;
  final String email;
  final String avatarUrl;
  final String specialty;
  final String licenseNumber;
  final String workplace;
  final DateTime submittedAt;
  final String status; // 'pending', 'verified', 'rejected'
  final String? rejectReason; // Field mới

  AdminDoctor({
    required this.verificationId,
    required this.userId,
    required this.fullName,
    required this.email,
    required this.avatarUrl,
    required this.specialty,
    required this.licenseNumber,
    required this.workplace,
    required this.submittedAt,
    required this.status,
    this.rejectReason,
  });

  AdminDoctor copyWith({String? status, String? rejectReason}) {
    return AdminDoctor(
      verificationId: verificationId,
      userId: userId,
      fullName: fullName,
      email: email,
      avatarUrl: avatarUrl,
      specialty: specialty,
      licenseNumber: licenseNumber,
      workplace: workplace,
      submittedAt: submittedAt,
      status: status ?? this.status,
      rejectReason: rejectReason ?? this.rejectReason,
    );
  }
}

class DoctorKpi {
  final int totalDoctors;
  final int pendingDoctors;
  final int verifiedDoctors;

  DoctorKpi({
    required this.totalDoctors,
    required this.pendingDoctors,
    required this.verifiedDoctors,
  });
}

abstract class AdminDoctorRepository {
  Future<DoctorKpi> getDoctorKpis();
  Future<List<AdminDoctor>> getDoctors({
    String status = 'all',
    String query = '',
    int page = 1,
    int limit = 10,
  });
  Future<void> approveDoctor(String verificationId);
  Future<void> rejectDoctor(String verificationId, String reason);
  Future<AdminDoctor> addVerifiedDoctor({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String licenseNumber,
    required String specialty,
    required String workplace,
  });
}

class MockAdminDoctorRepository implements AdminDoctorRepository {
  final List<AdminDoctor> _mockDoctors = [];

  MockAdminDoctorRepository() {
    _generateMockData();
  }

  void _generateMockData() {
    final now = DateTime.now();
    for (int i = 1; i <= 35; i++) {
      String status;
      String? rejectReason;

      if (i <= 8) {
        status = 'pending';
      } else if (i >= 30) {
        status = 'rejected';
        rejectReason = 'Chứng chỉ hành nghề không rõ ràng, yêu cầu chụp lại.';
      } else {
        status = 'verified';
      }

      _mockDoctors.add(
        AdminDoctor(
          verificationId: 'v_$i',
          userId: 'u_$i',
          fullName:
              'BS. Nguyễn Văn ${String.fromCharCode(64 + (i % 26 == 0 ? 26 : i % 26))}',
          email: 'doctor$i@meditwin.com',
          avatarUrl:
              'https://ui-avatars.com/api/?background=0D8ABC&color=fff&name=BS+$i',
          specialty: i % 3 == 0
              ? 'Tim mạch'
              : (i % 2 == 0 ? 'Nhi khoa' : 'Da liễu'),
          licenseNumber: 'CCHN-${10000 + i}',
          workplace: 'Bệnh viện ${i % 5 + 1}',
          submittedAt: now.subtract(Duration(days: i)),
          status: status,
          rejectReason: rejectReason,
        ),
      );
    }
  }

  @override
  Future<DoctorKpi> getDoctorKpis() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return DoctorKpi(
      totalDoctors: _mockDoctors.length,
      pendingDoctors: _mockDoctors.where((d) => d.status == 'pending').length,
      verifiedDoctors: _mockDoctors.where((d) => d.status == 'verified').length,
    );
  }

  @override
  Future<List<AdminDoctor>> getDoctors({
    String status = 'all',
    String query = '',
    int page = 1,
    int limit = 10,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));

    var filtered = _mockDoctors.where((d) {
      bool statusMatch = status == 'all' || d.status == status;
      bool queryMatch =
          query.isEmpty ||
          d.fullName.toLowerCase().contains(query.toLowerCase()) ||
          d.licenseNumber.toLowerCase().contains(query.toLowerCase());
      return statusMatch && queryMatch;
    }).toList();

    filtered.sort((a, b) => b.submittedAt.compareTo(a.submittedAt));

    final startIndex = (page - 1) * limit;
    if (startIndex >= filtered.length) return [];

    final endIndex = startIndex + limit > filtered.length
        ? filtered.length
        : startIndex + limit;
    return filtered.sublist(startIndex, endIndex);
  }

  @override
  Future<void> approveDoctor(String verificationId) async {
    await Future.delayed(const Duration(milliseconds: 800));
    final index = _mockDoctors.indexWhere(
      (d) => d.verificationId == verificationId,
    );
    if (index != -1) {
      _mockDoctors[index] = _mockDoctors[index].copyWith(status: 'verified');
    }
  }

  @override
  Future<void> rejectDoctor(String verificationId, String reason) async {
    await Future.delayed(const Duration(milliseconds: 800));
    final index = _mockDoctors.indexWhere(
      (d) => d.verificationId == verificationId,
    );
    if (index != -1) {
      _mockDoctors[index] = _mockDoctors[index].copyWith(
        status: 'rejected',
        rejectReason: reason,
      );
    }
  }

  @override
  Future<AdminDoctor> addVerifiedDoctor({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String licenseNumber,
    required String specialty,
    required String workplace,
  }) async {
    await Future.delayed(const Duration(milliseconds: 1000));

    final newDoc = AdminDoctor(
      verificationId: 'v_new_${DateTime.now().millisecondsSinceEpoch}',
      userId: 'u_new_${DateTime.now().millisecondsSinceEpoch}',
      fullName: fullName,
      email: email,
      avatarUrl:
          'https://ui-avatars.com/api/?background=0D8ABC&color=fff&name=${Uri.encodeComponent(fullName)}',
      specialty: specialty,
      licenseNumber: licenseNumber,
      workplace: workplace,
      submittedAt: DateTime.now(),
      status: 'verified', // Trường hợp 1: tự động duyệt
    );

    _mockDoctors.insert(0, newDoc);
    return newDoc;
  }
}

class RealAdminDoctorRepository implements AdminDoctorRepository {
  @override
  Future<DoctorKpi> getDoctorKpis() {
    throw UnimplementedError();
  }

  @override
  Future<List<AdminDoctor>> getDoctors({
    String status = 'all',
    String query = '',
    int page = 1,
    int limit = 10,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<void> approveDoctor(String verificationId) {
    throw UnimplementedError();
  }

  @override
  Future<void> rejectDoctor(String verificationId, String reason) {
    throw UnimplementedError();
  }

  @override
  Future<AdminDoctor> addVerifiedDoctor({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String licenseNumber,
    required String specialty,
    required String workplace,
  }) {
    throw UnimplementedError();
  }
}

final adminDoctorRepositoryProvider = Provider<AdminDoctorRepository>((ref) {
  return AppConstants.useMockData
      ? MockAdminDoctorRepository()
      : RealAdminDoctorRepository();
});
