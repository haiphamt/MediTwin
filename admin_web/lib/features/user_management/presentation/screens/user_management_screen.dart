import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/user_list_provider.dart';
import '../widgets/user_list_filter.dart';
import '../widgets/user_list_table.dart';
import '../../../dashboard/presentation/widgets/kpi_card.dart';
import '../../data/admin_user_repository.dart';

class UserManagementScreen extends ConsumerWidget {
  const UserManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(userListProvider);
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth >= 1024;
    final isTablet = screenWidth >= 768 && screenWidth < 1024;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: state.kpis == null 
        ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
        : RefreshIndicator(
            onRefresh: () => ref.read(userListProvider.notifier).loadData(),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Page Header
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Quản lý người dùng',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: AppColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Quản lý tài khoản bệnh nhân và người dùng hệ thống',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  // KPI Cards
                  _buildKpiGrid(state.kpis!, isDesktop, isTablet),
                  const SizedBox(height: 24),
                  
                  // Main Table Container
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        const UserListFilter(),
                        const SizedBox(
                          height: 500, // Fixed height or expanded based on layout needs
                          child: UserListTable(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
    );
  }

  Widget _buildKpiGrid(UserKpi kpiData, bool isDesktop, bool isTablet) {
    int crossAxisCount = isDesktop ? 3 : (isTablet ? 2 : 1);
    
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
                title: 'Tổng người dùng',
                value: kpiData.totalUsers,
                icon: Icons.group,
                iconColor: AppColors.primary,
                percentageChange: '5.2',
                isPositive: true,
                delayMs: 0,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: KpiCard(
                title: 'Đang hoạt động',
                value: kpiData.activeUsers,
                icon: Icons.how_to_reg,
                iconColor: const Color(0xFF0F9D58),
                percentageChange: '3.1',
                isPositive: true,
                delayMs: 100,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: KpiCard(
                title: 'Tài khoản mới (tuần)',
                value: kpiData.newUsersThisWeek,
                icon: Icons.person_add,
                iconColor: const Color(0xFFF4B400),
                percentageChange: '0.0', // Giả sử ổn định
                isPositive: true,
                delayMs: 200,
              ),
            ),
          ],
        );
      },
    );
  }
}
