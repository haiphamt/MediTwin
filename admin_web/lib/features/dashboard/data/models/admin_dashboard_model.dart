class AdminDashboardSummaryModel {
  final int totalUsers;
  final int verifiedDoctors;
  final int pendingProfiles;
  final int newForumPosts;
  final List<int> weeklyNewUsers; // Data for chart

  AdminDashboardSummaryModel({
    required this.totalUsers,
    required this.verifiedDoctors,
    required this.pendingProfiles,
    required this.newForumPosts,
    required this.weeklyNewUsers,
  });
}
