/// API Endpoints
class ApiEndpoints {
  ApiEndpoints._();

  static const String baseUrl = 'https://api.meditwin.vn/v1';

  // Auth
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String logout = '/auth/logout';

  // Verification
  static const String uploadCertificate = '/doctor/verification';
  static const String verificationStatus = '/doctor/verification/status';

  // Doctor
  static const String dashboardSummary = '/doctor/dashboard-summary';
  static const String doctorPatients = '/doctor/patients';

  // Forum
  static const String forumQuestions = '/forum/questions';

  // Chat
  static const String chatConversations = '/chat/conversations';

  // Admin
  static const String adminDashboard = '/admin/dashboard-summary';
  static const String adminUsers = '/admin/users';
  static const String adminForumReports = '/admin/forum/reports';
}
