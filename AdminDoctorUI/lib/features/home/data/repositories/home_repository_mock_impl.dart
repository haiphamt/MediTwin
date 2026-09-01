import '../../domain/entities/dashboard_data.dart';
import '../../domain/repositories/home_repository.dart';
import '../models/dashboard_data_model.dart';

class HomeRepositoryMockImpl implements HomeRepository {
  @override
  Future<DashboardData> getDashboardData({bool isEmpty = false}) async {
    await Future.delayed(const Duration(seconds: 2));

    if (isEmpty) {
      return DashboardDataModel.fromJson({
        'unansweredForumQuestions': 0,
        'unreadChatMessages': 0,
        'grantedPatients': 0,
        'publishedPosts': 0,
        'recentActivities': [],
      }).toEntity();
    }

    return DashboardDataModel.fromJson({
      'unansweredForumQuestions': 5,
      'unreadChatMessages': 12,
      'grantedPatients': 24,
      'publishedPosts': 38,
      'recentActivities': [
        {
          'id': 'a1',
          'type': 'forum',
          'title': 'Câu hỏi mới về huyết áp',
          'description':
              'Một bệnh nhân vừa đặt câu hỏi trong chuyên mục Tim mạch.',
          'timestamp': DateTime.now()
              .subtract(const Duration(minutes: 5))
              .toIso8601String(),
        },
        {
          'id': 'a2',
          'type': 'chat',
          'title': 'Tin nhắn từ Trần Văn A',
          'description': 'Bác sĩ cho tôi hỏi về liều lượng thuốc được không?',
          'timestamp': DateTime.now()
              .subtract(const Duration(hours: 1))
              .toIso8601String(),
        },
        {
          'id': 'a3',
          'type': 'access',
          'title': 'Được cấp quyền xem hồ sơ',
          'description':
              'Bệnh nhân Nguyễn Thị B vừa cấp quyền xem hồ sơ bệnh án.',
          'timestamp': DateTime.now()
              .subtract(const Duration(hours: 3))
              .toIso8601String(),
        },
        {
          'id': 'a4',
          'type': 'forum',
          'title': 'Câu hỏi mới về dị ứng',
          'description': 'Câu hỏi cần giải đáp trong chuyên mục Da liễu.',
          'timestamp': DateTime.now()
              .subtract(const Duration(days: 1))
              .toIso8601String(),
        },
        {
          'id': 'a5',
          'type': 'chat',
          'title': 'Tin nhắn từ Lê C',
          'description': 'Cảm ơn bác sĩ đã tư vấn nhiệt tình.',
          'timestamp': DateTime.now()
              .subtract(const Duration(days: 1, hours: 2))
              .toIso8601String(),
        },
      ],
    }).toEntity();
  }
}
