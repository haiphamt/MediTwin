import 'package:flutter/material.dart';
import '../../features/dashboard/presentation/screens/admin_dashboard_screen.dart';
import '../../features/doctor_verification/presentation/screens/verification_list_screen.dart';
import '../../features/forum_moderation/presentation/screens/forum_moderation_screen.dart';
import '../../features/user_management/presentation/screens/user_management_screen.dart';
import '../../features/settings/presentation/screens/admin_settings_screen.dart';
import '../widgets/admin_sidebar.dart';
import '../widgets/admin_top_bar.dart';

class AdminMainLayout extends StatefulWidget {
  const AdminMainLayout({super.key});

  @override
  State<AdminMainLayout> createState() => _AdminMainLayoutState();
}

class _AdminMainLayoutState extends State<AdminMainLayout> {
  int _selectedIndex = 0;

  final List<String> _titles = [
    'Dashboard',
    'Quản lý bác sĩ',
    'Kiểm duyệt Forum',
    'Quản lý người dùng',
    'Cài đặt hệ thống',
  ];

  final List<String> _subtitles = [
    'Tổng quan hệ thống',
    'Xác minh & Hồ sơ bác sĩ',
    'Báo cáo & Nội dung diễn đàn',
    'Tài khoản & Phân quyền',
    'Cấu hình ứng dụng',
  ];

  @override
  Widget build(BuildContext context) {
    final pages = [
      AdminDashboardScreen(onNavigateToDoctors: () => setState(() => _selectedIndex = 1)),
      const VerificationListScreen(),
      const ForumModerationScreen(),
      const UserManagementScreen(),
      const AdminSettingsScreen(),
    ];

    return Scaffold(
      body: Row(
        children: [
          AdminSidebar(
            currentIndex: _selectedIndex,
            onItemSelected: (index) {
              if (index < pages.length) {
                setState(() => _selectedIndex = index);
              }
            },
          ),
          Expanded(
            child: Column(
              children: [
                AdminTopBar(
                  title: _titles[_selectedIndex],
                  subtitle: _subtitles[_selectedIndex],
                  onSelectTab: (index) {
                    if (index < pages.length) {
                      setState(() => _selectedIndex = index);
                    }
                  },
                ),
                Expanded(
                  child: pages[_selectedIndex],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


