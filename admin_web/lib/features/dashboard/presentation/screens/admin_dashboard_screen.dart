import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/kpi_card.dart';
import '../widgets/registration_chart.dart';
import '../widgets/recent_doctor_list.dart';

class AdminDashboardScreen extends ConsumerWidget {
  final VoidCallback? onNavigateToDoctors;

  const AdminDashboardScreen({super.key, this.onNavigateToDoctors});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth >= 1024;
    final isTablet = screenWidth >= 768 && screenWidth < 1024;
    final state = ref.watch(dashboardProvider);

    if (state.isLoading && state.kpiData == null) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: CircularProgressIndicator(
            color: AppColors.primary,
            strokeWidth: 3,
          ),
        ),
      );
    }

    if (state.error != null && state.kpiData == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.errorContainer),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline_rounded, color: AppColors.error, size: 48),
                const SizedBox(height: 16),
                Text(
                  'Không thể tải dữ liệu Dashboard: ${state.error}',
                  style: const TextStyle(color: AppColors.error, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () => ref.read(dashboardProvider.notifier).loadData(),
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Thử lại'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    enabledMouseCursor: SystemMouseCursors.click,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: () => ref.read(dashboardProvider.notifier).loadData(),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Header Banner
              _buildWelcomeBanner(context),
              const SizedBox(height: 24),

              // KPI Cards Section
              if (state.kpiData != null) _buildKpiGrid(state.kpiData!, isDesktop, isTablet),
              const SizedBox(height: 24),

              // Chart and Recent Doctors List Section
              if (isDesktop)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 6,
                      child: RegistrationChart(data: state.dailyRegistrations),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      flex: 4,
                      child: RecentDoctorList(
                        doctors: state.recentDoctors,
                        onNavigateToDoctors: onNavigateToDoctors,
                      ),
                    ),
                  ],
                )
              else
                Column(
                  children: [
                    RegistrationChart(data: state.dailyRegistrations),
                    const SizedBox(height: 24),
                    RecentDoctorList(
                      doctors: state.recentDoctors,
                      onNavigateToDoctors: onNavigateToDoctors,
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeBanner(BuildContext context) {
    final now = DateTime.now();
    final dateStr = 'Ngày ${now.day} tháng ${now.month}, ${now.year}';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary,
            AppColors.primaryContainer,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        dateStr,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  'Tổng quan Hệ thống MediTwin',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Chào mừng quay trở lại. Đây là thông kê tình hình hoạt động bác sĩ và bài viết mới nhất.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.health_and_safety_outlined,
              color: Colors.white,
              size: 40,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKpiGrid(dynamic kpiData, bool isDesktop, bool isTablet) {
    int crossAxisCount = isDesktop ? 4 : (isTablet ? 2 : 1);

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.maxWidth - (crossAxisCount - 1) * 24) / crossAxisCount;

        return Wrap(
          spacing: 24,
          runSpacing: 24,
          children: [
            SizedBox(
              width: cardWidth,
              child: KpiCard(
                title: 'Tổng Bác sĩ',
                value: kpiData.totalDoctors,
                icon: Icons.medical_services_outlined,
                iconColor: AppColors.primary,
                percentageChange: '12',
                isPositive: true,
                delayMs: 0,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: KpiCard(
                title: 'Người dùng mới',
                value: kpiData.newUsers,
                icon: Icons.group_add_outlined,
                iconColor: const Color(0xFF0288D1),
                percentageChange: '8',
                isPositive: true,
                delayMs: 100,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: KpiCard(
                title: 'Bài viết Forum',
                value: kpiData.totalPosts,
                icon: Icons.forum_outlined,
                iconColor: Colors.purple,
                percentageChange: '5',
                isPositive: false,
                delayMs: 200,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: KpiCard(
                title: 'Chờ duyệt',
                value: kpiData.pendingDoctors,
                icon: Icons.pending_actions_outlined,
                iconColor: AppColors.warning,
                percentageChange: '2',
                isPositive: true,
                delayMs: 300,
              ),
            ),
          ],
        );
      },
    );
  }
}
