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
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            )
          : RefreshIndicator(
              onRefresh: () => ref.read(userListProvider.notifier).loadData(),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24.0,
                  vertical: 16.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // KPI Cards
                    _buildKpiGrid(state.kpis!, isDesktop, isTablet),
                    const SizedBox(height: 24),

                    // Main Table Container
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(
                              0xFF0F172A,
                            ).withValues(alpha: 0.03),
                            blurRadius: 20,
                            offset: const Offset(0, 4),
                          ),
                        ],
                        border: Border.all(
                          color: AppColors.outlineVariant.withValues(
                            alpha: 0.6,
                          ),
                        ),
                      ),
                      padding: const EdgeInsets.all(24),
                      child: const Column(
                        children: [
                          UserListFilter(),
                          SizedBox(height: 520, child: UserListTable()),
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
        final cardWidth =
            (constraints.maxWidth - (crossAxisCount - 1) * 20) / crossAxisCount;

        return Wrap(
          spacing: 20,
          runSpacing: 20,
          children: [
            SizedBox(
              width: cardWidth,
              child: KpiCard(
                title: 'Tổng người dùng',
                value: kpiData.totalUsers,
                icon: Icons.group_rounded,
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
                icon: Icons.how_to_reg_rounded,
                iconColor: AppColors.accentTeal,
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
                icon: Icons.person_add_rounded,
                iconColor: AppColors.warning,
                percentageChange: '0.0',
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
