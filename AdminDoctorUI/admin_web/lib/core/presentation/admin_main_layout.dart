import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../../features/dashboard/presentation/screens/admin_dashboard_screen.dart';
import '../../features/doctor_verification/presentation/screens/verification_list_screen.dart';
import '../../features/forum_moderation/presentation/screens/forum_moderation_screen.dart';
import '../../features/settings/presentation/screens/admin_settings_topics_screen.dart';
import '../widgets/admin_sidebar.dart';
import '../widgets/admin_top_bar.dart';

class AdminMainLayout extends StatefulWidget {
  const AdminMainLayout({super.key});
  @override
  State<AdminMainLayout> createState() => _AdminMainLayoutState();
}

class _AdminMainLayoutState extends State<AdminMainLayout> {
  int _selectedIndex = 0;
  static const _titles = [
    'Tổng quan cộng đồng',
    'Xác minh bác sĩ',
    'Kiểm duyệt forum',
    'Chuyên mục forum',
  ];
  static const _subtitles = [
    'Hoạt động và yêu cầu cần xử lý',
    'Hồ sơ và giấy phép hành nghề',
    'Báo cáo bài viết và bình luận',
    'Quản lý nội dung chuyên mục',
  ];

  void _switchPage(int index) {
    if (index != _selectedIndex && index >= 0 && index < _titles.length) {
      setState(() => _selectedIndex = index);
    }
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 700;
    final pages = [
      AdminDashboardScreen(
        onNavigateToDoctors: () => _switchPage(1),
        onNavigateToTab: _switchPage,
      ),
      const VerificationListScreen(),
      const ForumModerationScreen(),
      const AdminSettingsTopicsScreen(),
    ];
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: compact ? AppBar(title: const Text('MediTwin Admin')) : null,
      drawer: compact
          ? Drawer(
              child: SafeArea(
                child: AdminSidebar(
                  currentIndex: _selectedIndex,
                  onItemSelected: (index) {
                    Navigator.pop(context);
                    _switchPage(index);
                  },
                  expanded: true,
                ),
              ),
            )
          : null,
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!compact)
            AdminSidebar(
              currentIndex: _selectedIndex,
              onItemSelected: _switchPage,
            ),
          Expanded(
            child: Column(
              children: [
                AdminTopBar(
                  title: _titles[_selectedIndex],
                  subtitle: _subtitles[_selectedIndex],
                ),
                const Divider(height: 1),
                Expanded(child: pages[_selectedIndex]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
