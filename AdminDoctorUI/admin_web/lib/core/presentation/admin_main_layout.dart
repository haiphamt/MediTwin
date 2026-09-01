import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../../features/dashboard/presentation/screens/admin_dashboard_screen.dart';
import '../../features/doctor_verification/presentation/screens/verification_list_screen.dart';
import '../../features/forum_moderation/presentation/screens/forum_moderation_screen.dart';
import '../../features/user_management/presentation/screens/user_management_screen.dart';
import '../../features/settings/presentation/screens/admin_settings_screen.dart';
import '../../features/settings/presentation/screens/admin_settings_profile_screen.dart';
import '../widgets/admin_sidebar.dart';
import '../widgets/admin_top_bar.dart';

class AdminMainLayout extends StatefulWidget {
  const AdminMainLayout({super.key});

  @override
  State<AdminMainLayout> createState() => _AdminMainLayoutState();
}

class _AdminMainLayoutState extends State<AdminMainLayout>
    with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;
  late AnimationController _pageAnimController;
  late Animation<double> _pageFadeAnim;
  late Animation<Offset> _pageSlideAnim;

  final List<String> _titles = [
    'Dashboard',
    'Quản lý bác sĩ',
    'Kiểm duyệt Forum',
    'Quản lý người dùng',
    'Cài đặt hệ thống',
    'Hồ sơ cá nhân',
  ];

  final List<String> _subtitles = [
    'Tổng quan hệ thống',
    'Xác minh & Hồ sơ bác sĩ',
    'Báo cáo & Nội dung diễn đàn',
    'Tài khoản & Phân quyền',
    'Cấu hình ứng dụng',
    'Thông tin tài khoản Admin',
  ];

  @override
  void initState() {
    super.initState();
    _pageAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
    _pageFadeAnim = CurvedAnimation(
      parent: _pageAnimController,
      curve: Curves.easeOut,
    );
    _pageSlideAnim =
        Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _pageAnimController,
            curve: Curves.easeOutCubic,
          ),
        );
    _pageAnimController.forward();
  }

  @override
  void dispose() {
    _pageAnimController.dispose();
    super.dispose();
  }

  void _switchPage(int index) {
    if (index == _selectedIndex || index >= 6) return;
    _pageAnimController.forward(from: 0);
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      AdminDashboardScreen(
        onNavigateToDoctors: () => _switchPage(1),
        onNavigateToTab: _switchPage,
      ),
      const VerificationListScreen(),
      const ForumModerationScreen(),
      const UserManagementScreen(),
      const AdminSettingsScreen(),
      const AdminSettingsProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Dark Sidebar ───────────────────────────────────────────────
          AdminSidebar(
            currentIndex: _selectedIndex,
            onItemSelected: _switchPage,
          ),

          // ── Content Area ───────────────────────────────────────────────
          Expanded(
            child: Column(
              children: [
                AdminTopBar(
                  title: _titles[_selectedIndex],
                  subtitle: _subtitles[_selectedIndex],
                  onSelectTab: _switchPage,
                ),
                // Subtle divider
                Container(
                  height: 1,
                  margin: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xxl,
                  ),
                  color: AppColors.outlineVariant,
                ),
                // Page content with fade+slide transition
                Expanded(
                  child: FadeTransition(
                    opacity: _pageFadeAnim,
                    child: SlideTransition(
                      position: _pageSlideAnim,
                      child: pages[_selectedIndex],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
