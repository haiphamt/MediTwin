import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';

class AdminUser {
  final String userId;
  final String fullName;
  final String email;
  final String phoneNumber;
  final String avatarUrl;
  final String role; // 'patient', 'doctor', 'admin'
  final String status; // 'active', 'disabled'
  final DateTime createdAt;
  final bool
  isVerifiedDoctor; // True nếu role='doctor' và DOCTOR_VERIFICATION.Status='verified'

  AdminUser({
    required this.userId,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.avatarUrl,
    required this.role,
    required this.status,
    required this.createdAt,
    this.isVerifiedDoctor = false,
  });

  AdminUser copyWith({
    String? fullName,
    String? email,
    String? phoneNumber,
    String? status,
  }) {
    return AdminUser(
      userId: userId,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      avatarUrl: avatarUrl,
      role: role,
      status: status ?? this.status,
      createdAt: createdAt,
      isVerifiedDoctor: isVerifiedDoctor,
    );
  }
}

class UserKpi {
  final int totalUsers;
  final int activeUsers;
  final int newUsersThisWeek;

  UserKpi({
    required this.totalUsers,
    required this.activeUsers,
    required this.newUsersThisWeek,
  });
}

abstract class AdminUserRepository {
  Future<UserKpi> getUserKpis();
  Future<List<AdminUser>> getUsers({
    String tab = 'all',
    String query = '',
    int page = 1,
    int limit = 10,
  });
  Future<AdminUser> addUser({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String role,
    String? licenseNumber,
    String? specialty,
    String? workplace,
  });
  Future<void> editUser(
    String userId,
    String fullName,
    String email,
    String phoneNumber,
  );
  Future<void> toggleUserStatus(String userId, String currentStatus);
}

class MockAdminUserRepository implements AdminUserRepository {
  final List<AdminUser> _mockUsers = [];

  MockAdminUserRepository() {
    _generateMockData();
  }

  void _generateMockData() {
    final now = DateTime.now();
    for (int i = 1; i <= 45; i++) {
      String role = i % 10 == 0 ? 'admin' : (i % 3 == 0 ? 'doctor' : 'patient');
      String status = i % 7 == 0 ? 'disabled' : 'active';
      bool isVerifiedDoctor = role == 'doctor' && i % 2 == 0;

      _mockUsers.add(
        AdminUser(
          userId: 'USR-${8000 + i}',
          fullName: 'Người dùng $i',
          email: 'user$i@example.com',
          phoneNumber: '0901234${i.toString().padLeft(3, '0')}',
          avatarUrl:
              'https://ui-avatars.com/api/?background=0D8ABC&color=fff&name=User+$i',
          role: role,
          status: status,
          createdAt: now.subtract(
            Duration(days: i % 14),
          ), // Some in last 7 days
          isVerifiedDoctor: isVerifiedDoctor,
        ),
      );
    }
  }

  @override
  Future<UserKpi> getUserKpis() async {
    await Future.delayed(const Duration(milliseconds: 300));
    final now = DateTime.now();
    final sevenDaysAgo = now.subtract(const Duration(days: 7));

    return UserKpi(
      totalUsers: _mockUsers.length,
      activeUsers: _mockUsers.where((u) => u.status == 'active').length,
      newUsersThisWeek: _mockUsers
          .where((u) => u.createdAt.isAfter(sevenDaysAgo))
          .length,
    );
  }

  @override
  Future<List<AdminUser>> getUsers({
    String tab = 'all',
    String query = '',
    int page = 1,
    int limit = 10,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));

    var filtered = _mockUsers.where((u) {
      // Tab filter
      bool tabMatch = true;
      if (tab == 'active') tabMatch = u.status == 'active';
      if (tab == 'disabled') tabMatch = u.status == 'disabled';
      if (tab == 'verified') tabMatch = u.isVerifiedDoctor;

      // Query filter
      bool queryMatch =
          query.isEmpty ||
          u.fullName.toLowerCase().contains(query.toLowerCase()) ||
          u.email.toLowerCase().contains(query.toLowerCase()) ||
          u.userId.toLowerCase().contains(query.toLowerCase());

      return tabMatch && queryMatch;
    }).toList();

    filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    final startIndex = (page - 1) * limit;
    if (startIndex >= filtered.length) return [];

    final endIndex = startIndex + limit > filtered.length
        ? filtered.length
        : startIndex + limit;
    return filtered.sublist(startIndex, endIndex);
  }

  @override
  Future<AdminUser> addUser({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String role,
    String? licenseNumber,
    String? specialty,
    String? workplace,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));
    final newUser = AdminUser(
      userId:
          'USR-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      fullName: fullName,
      email: email,
      phoneNumber: phoneNumber,
      avatarUrl:
          'https://ui-avatars.com/api/?background=0D8ABC&color=fff&name=${Uri.encodeComponent(fullName)}',
      role: role,
      status: 'active',
      createdAt: DateTime.now(),
      isVerifiedDoctor: role == 'doctor', // Auto verified in this flow
    );
    _mockUsers.insert(0, newUser);
    return newUser;
  }

  @override
  Future<void> editUser(
    String userId,
    String fullName,
    String email,
    String phoneNumber,
  ) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = _mockUsers.indexWhere((u) => u.userId == userId);
    if (index != -1) {
      _mockUsers[index] = _mockUsers[index].copyWith(
        fullName: fullName,
        email: email,
        phoneNumber: phoneNumber,
      );
    }
  }

  @override
  Future<void> toggleUserStatus(String userId, String currentStatus) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = _mockUsers.indexWhere((u) => u.userId == userId);
    if (index != -1) {
      _mockUsers[index] = _mockUsers[index].copyWith(
        status: currentStatus == 'active' ? 'disabled' : 'active',
      );
    }
  }
}

class RealAdminUserRepository implements AdminUserRepository {
  @override
  Future<UserKpi> getUserKpis() {
    throw UnimplementedError();
  }

  @override
  Future<List<AdminUser>> getUsers({
    String tab = 'all',
    String query = '',
    int page = 1,
    int limit = 10,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<AdminUser> addUser({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String role,
    String? licenseNumber,
    String? specialty,
    String? workplace,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<void> editUser(
    String userId,
    String fullName,
    String email,
    String phoneNumber,
  ) {
    throw UnimplementedError();
  }

  @override
  Future<void> toggleUserStatus(String userId, String currentStatus) {
    throw UnimplementedError();
  }
}

final adminUserRepositoryProvider = Provider<AdminUserRepository>((ref) {
  return AppConstants.useMockData
      ? MockAdminUserRepository()
      : RealAdminUserRepository();
});
