import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';

// Models
class KpiData {
  final int totalDoctors;
  final int totalUsers;
  final int newUsers;
  final int totalPosts;
  final int pendingDoctors;

  KpiData({
    required this.totalDoctors,
    required this.totalUsers,
    required this.newUsers,
    required this.totalPosts,
    required this.pendingDoctors,
  });
}

class NewDoctorRegistration {
  final String id;
  final String name;
  final String specialty;
  final String avatarUrl;
  final String status; // 'pending' or 'approved'
  final DateTime submittedAt;

  NewDoctorRegistration({
    required this.id,
    required this.name,
    required this.specialty,
    required this.avatarUrl,
    required this.status,
    required this.submittedAt,
  });
}

class DailyRegistrationCount {
  final DateTime date;
  final int doctorCount;
  final int patientCount;

  DailyRegistrationCount({
    required this.date,
    required this.doctorCount,
    required this.patientCount,
  });
}

// Repository Interface
abstract class AdminDashboardRepository {
  Future<KpiData> getKpiData();
  Future<List<NewDoctorRegistration>> getRecentDoctorRegistrations();
  Future<List<DailyRegistrationCount>> getDailyRegistrations(int days);
}

// Mock Implementation
class MockAdminDashboardRepository implements AdminDashboardRepository {
  @override
  Future<KpiData> getKpiData() async {
    await Future.delayed(const Duration(milliseconds: 600));
    return KpiData(
      totalDoctors: 124, // Verified doctors count
      totalUsers: 1450, // Total registered users
      newUsers: 45, // Users created in last 30 days
      totalPosts: 382,
      pendingDoctors: 3, // Only 'pending' status in DOCTOR_VERIFICATION
    );
  }

  @override
  Future<List<NewDoctorRegistration>> getRecentDoctorRegistrations() async {
    await Future.delayed(const Duration(milliseconds: 800));
    return [
      NewDoctorRegistration(
        id: 'doc1',
        name: 'BS. Nguyễn Văn A',
        specialty: 'Tim mạch',
        avatarUrl:
            'https://ui-avatars.com/api/?background=0D8ABC&color=fff&name=BS+A',
        status: 'pending',
        submittedAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      NewDoctorRegistration(
        id: 'doc2',
        name: 'BS. Trần Thị B',
        specialty: 'Nhi khoa',
        avatarUrl:
            'https://ui-avatars.com/api/?background=0D8ABC&color=fff&name=BS+B',
        status: 'pending',
        submittedAt: DateTime.now().subtract(const Duration(hours: 5)),
      ),
      NewDoctorRegistration(
        id: 'doc3',
        name: 'BS. Lê Văn C',
        specialty: 'Da liễu',
        avatarUrl:
            'https://ui-avatars.com/api/?background=0D8ABC&color=fff&name=BS+C',
        status: 'pending',
        submittedAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      NewDoctorRegistration(
        id: 'doc4',
        name: 'BS. Phạm Thị D',
        specialty: 'Răng Hàm Mặt',
        avatarUrl:
            'https://ui-avatars.com/api/?background=0D8ABC&color=fff&name=BS+D',
        status: 'approved',
        submittedAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
    ];
  }

  @override
  Future<List<DailyRegistrationCount>> getDailyRegistrations(int days) async {
    await Future.delayed(const Duration(milliseconds: 700));
    final now = DateTime.now();
    return List.generate(days, (index) {
      final date = now.subtract(Duration(days: days - 1 - index));
      // Mock data logic to ensure consistency
      return DailyRegistrationCount(
        date: date,
        doctorCount: 2 + (index % 3),
        patientCount: 5 + (index % 5) * 2,
      );
    });
  }
}

// Real Implementation (Placeholder)
class RealAdminDashboardRepository implements AdminDashboardRepository {
  @override
  Future<KpiData> getKpiData() async {
    throw UnimplementedError('API not ready');
  }

  @override
  Future<List<NewDoctorRegistration>> getRecentDoctorRegistrations() async {
    throw UnimplementedError('API not ready');
  }

  @override
  Future<List<DailyRegistrationCount>> getDailyRegistrations(int days) async {
    throw UnimplementedError('API not ready');
  }
}

// Provider
final adminDashboardRepositoryProvider = Provider<AdminDashboardRepository>((
  ref,
) {
  if (AppConstants.useMockData) {
    return MockAdminDashboardRepository();
  } else {
    return RealAdminDashboardRepository();
  }
});
