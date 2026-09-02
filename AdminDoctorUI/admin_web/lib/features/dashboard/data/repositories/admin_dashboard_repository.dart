import '../models/admin_dashboard_model.dart';

class AdminDashboardRepository {
  Future<AdminDashboardSummaryModel> getSummary() async {
    await Future.delayed(const Duration(milliseconds: 800));
    return AdminDashboardSummaryModel(
      totalUsers: 1250,
      verifiedDoctors: 45,
      pendingProfiles: 8,
      newForumPosts: 124,
      weeklyNewUsers: [10, 25, 40, 30, 60, 45, 80],
    );
  }
}
