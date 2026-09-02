import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';

class Topic {
  final String id;
  final String name;
  final String description;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int postCount;

  Topic({
    required this.id,
    required this.name,
    required this.description,
    required this.createdAt,
    required this.updatedAt,
    required this.postCount,
  });

  Topic copyWith({
    String? name,
    String? description,
    DateTime? updatedAt,
    int? postCount,
  }) {
    return Topic(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      postCount: postCount ?? this.postCount,
    );
  }
}

class AdminProfile {
  final String id;
  final String fullName;
  final String email;
  final String avatarUrl;

  AdminProfile({
    required this.id,
    required this.fullName,
    required this.email,
    required this.avatarUrl,
  });

  AdminProfile copyWith({String? fullName}) {
    return AdminProfile(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email,
      avatarUrl: avatarUrl,
    );
  }
}

class NotificationSetting {
  final String key;
  final String title;
  final String description;
  final bool isEnabled;

  NotificationSetting({
    required this.key,
    required this.title,
    required this.description,
    required this.isEnabled,
  });

  NotificationSetting copyWith({bool? isEnabled}) {
    return NotificationSetting(
      key: key,
      title: title,
      description: description,
      isEnabled: isEnabled ?? this.isEnabled,
    );
  }
}

abstract class AdminSettingsRepository {
  // Topics
  Future<List<Topic>> getTopics();
  Future<Topic> addTopic(String name, String description);
  Future<void> updateTopic(String id, String name, String description);
  Future<void> deleteTopic(String id);

  // Profile
  Future<AdminProfile> getAdminProfile();
  Future<void> updateAdminProfile(String name);
  Future<bool> changePassword(String oldPassword, String newPassword);

  // Notifications
  Future<List<NotificationSetting>> getNotificationSettings();
  Future<void> toggleNotification(String key, bool value);
}

class MockAdminSettingsRepository implements AdminSettingsRepository {
  final List<Topic> _mockTopics = [
    Topic(
      id: 't1',
      name: 'Tim mạch',
      description: 'Các vấn đề về tim',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      postCount: 12,
    ),
    Topic(
      id: 't2',
      name: 'Nhi khoa',
      description: 'Bệnh lý ở trẻ em',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      postCount: 5,
    ),
    Topic(
      id: 't3',
      name: 'Dinh dưỡng',
      description: 'Chế độ ăn uống khỏe mạnh',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      postCount: 8,
    ),
    Topic(
      id: 't4',
      name: 'Da liễu',
      description: 'Bệnh ngoài da',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      postCount: 0,
    ), // Can delete
    Topic(
      id: 't5',
      name: 'Sản khoa',
      description: 'Sức khỏe sinh sản',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      postCount: 20,
    ),
  ];

  AdminProfile _mockProfile = AdminProfile(
    id: 'admin_1',
    fullName: 'Admin System',
    email: 'admin@meditwin.com',
    avatarUrl:
        'https://ui-avatars.com/api/?background=0D8ABC&color=fff&name=Admin+System',
  );

  final List<NotificationSetting> _mockSettings = [
    NotificationSetting(
      key: 'doctor_pending',
      title: 'Bác sĩ mới chờ duyệt',
      description: 'Nhận thông báo khi có hồ sơ bác sĩ mới đăng ký.',
      isEnabled: true,
    ),
    NotificationSetting(
      key: 'violation_report',
      title: 'Báo cáo vi phạm',
      description: 'Nhận thông báo khi có bài viết bị người dùng báo cáo.',
      isEnabled: true,
    ),
    NotificationSetting(
      key: 'post_pending',
      title: 'Bài viết chờ duyệt',
      description: 'Nhận thông báo khi có bài viết cần admin kiểm duyệt.',
      isEnabled: false,
    ),
  ];

  @override
  Future<List<Topic>> getTopics() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return List.from(_mockTopics);
  }

  @override
  Future<Topic> addTopic(String name, String description) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final newTopic = Topic(
      id: 't_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      description: description,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      postCount: 0,
    );
    _mockTopics.add(newTopic);
    return newTopic;
  }

  @override
  Future<void> updateTopic(String id, String name, String description) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = _mockTopics.indexWhere((t) => t.id == id);
    if (index != -1) {
      _mockTopics[index] = _mockTopics[index].copyWith(
        name: name,
        description: description,
        updatedAt: DateTime.now(),
      );
    }
  }

  @override
  Future<void> deleteTopic(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final topic = _mockTopics.firstWhere((t) => t.id == id);
    if (topic.postCount > 0) {
      throw Exception(
        'Không thể xóa chuyên mục vì có ${topic.postCount} bài viết. Vui lòng di chuyển hoặc xóa bài viết trước.',
      );
    }
    _mockTopics.removeWhere((t) => t.id == id);
  }

  @override
  Future<AdminProfile> getAdminProfile() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _mockProfile;
  }

  @override
  Future<void> updateAdminProfile(String name) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _mockProfile = _mockProfile.copyWith(fullName: name);
  }

  @override
  Future<bool> changePassword(String oldPassword, String newPassword) async {
    await Future.delayed(const Duration(milliseconds: 800));
    if (oldPassword != '12345') {
      // Mock check
      throw Exception('Mật khẩu cũ không chính xác');
    }
    return true;
  }

  @override
  Future<List<NotificationSetting>> getNotificationSettings() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return List.from(_mockSettings);
  }

  @override
  Future<void> toggleNotification(String key, bool value) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = _mockSettings.indexWhere((s) => s.key == key);
    if (index != -1) {
      _mockSettings[index] = _mockSettings[index].copyWith(isEnabled: value);
    }
  }
}

class RealAdminSettingsRepository implements AdminSettingsRepository {
  @override
  Future<List<Topic>> getTopics() => throw UnimplementedError();
  @override
  Future<Topic> addTopic(String name, String description) =>
      throw UnimplementedError();
  @override
  Future<void> updateTopic(String id, String name, String description) =>
      throw UnimplementedError();
  @override
  Future<void> deleteTopic(String id) => throw UnimplementedError();

  @override
  Future<AdminProfile> getAdminProfile() => throw UnimplementedError();
  @override
  Future<void> updateAdminProfile(String name) => throw UnimplementedError();
  @override
  Future<bool> changePassword(String oldPassword, String newPassword) =>
      throw UnimplementedError();

  @override
  Future<List<NotificationSetting>> getNotificationSettings() =>
      throw UnimplementedError();
  @override
  Future<void> toggleNotification(String key, bool value) =>
      throw UnimplementedError();
}

final adminSettingsRepositoryProvider = Provider<AdminSettingsRepository>((
  ref,
) {
  return AppConstants.useMockData
      ? MockAdminSettingsRepository()
      : RealAdminSettingsRepository();
});
