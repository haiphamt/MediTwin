enum ActivityType { forum, chat, access }

class RecentActivity {
  final String id;
  final ActivityType type;
  final String title;
  final String description;
  final DateTime timestamp;

  const RecentActivity({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.timestamp,
  });
}

class DashboardData {
  final int unansweredForumQuestions;
  final int unreadChatMessages;
  final int grantedPatients;
  final int publishedPosts;
  final List<RecentActivity> recentActivities;

  const DashboardData({
    required this.unansweredForumQuestions,
    required this.unreadChatMessages,
    required this.grantedPatients,
    required this.publishedPosts,
    required this.recentActivities,
  });
}
