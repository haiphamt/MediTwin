import '../../domain/entities/dashboard_data.dart';

class RecentActivityModel {
  final String id;
  final String type;
  final String title;
  final String description;
  final String timestamp;

  RecentActivityModel({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.timestamp,
  });

  factory RecentActivityModel.fromJson(Map<String, dynamic> json) =>
      RecentActivityModel(
        id: json['id'],
        type: json['type'],
        title: json['title'],
        description: json['description'],
        timestamp: json['timestamp'],
      );

  RecentActivity toEntity() {
    ActivityType activityType;
    switch (type) {
      case 'forum':
        activityType = ActivityType.forum;
        break;
      case 'chat':
        activityType = ActivityType.chat;
        break;
      case 'access':
        activityType = ActivityType.access;
        break;
      default:
        activityType = ActivityType.forum;
    }

    return RecentActivity(
      id: id,
      type: activityType,
      title: title,
      description: description,
      timestamp: DateTime.parse(timestamp),
    );
  }
}

class DashboardDataModel {
  final int unansweredForumQuestions;
  final int unreadChatMessages;
  final int grantedPatients;
  final int publishedPosts;
  final List<RecentActivityModel> recentActivities;

  DashboardDataModel({
    required this.unansweredForumQuestions,
    required this.unreadChatMessages,
    required this.grantedPatients,
    required this.publishedPosts,
    required this.recentActivities,
  });

  factory DashboardDataModel.fromJson(Map<String, dynamic> json) {
    return DashboardDataModel(
      unansweredForumQuestions: json['unansweredForumQuestions'] ?? 0,
      unreadChatMessages: json['unreadChatMessages'] ?? 0,
      grantedPatients: json['grantedPatients'] ?? 0,
      publishedPosts: json['publishedPosts'] ?? 0,
      recentActivities:
          (json['recentActivities'] as List?)
              ?.map((e) => RecentActivityModel.fromJson(e))
              .toList() ??
          [],
    );
  }

  DashboardData toEntity() => DashboardData(
    unansweredForumQuestions: unansweredForumQuestions,
    unreadChatMessages: unreadChatMessages,
    grantedPatients: grantedPatients,
    publishedPosts: publishedPosts,
    recentActivities: recentActivities.map((e) => e.toEntity()).toList(),
  );
}
