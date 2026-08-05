import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/doctor_list_provider.dart';
import '../widgets/doctor_list_filter.dart';
import '../widgets/doctor_list_table.dart';
import '../../../dashboard/presentation/widgets/kpi_card.dart';
import '../../data/admin_doctor_repository.dart';

class VerificationListScreen extends ConsumerWidget {
  const VerificationListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(doctorListProvider);
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth >= 1024;
    final isTablet = screenWidth >= 768 && screenWidth < 1024;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: state.kpis == null 
        ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
        : RefreshIndicator(
            onRefresh: () => ref.read(doctorListProvider.notifier).loadData(),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Page Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Quản lý bác sĩ',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: AppColors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Xét duyệt và quản lý hồ sơ đăng ký hành nghề của bác sĩ',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ],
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
                        DoctorListFilter(pendingCount: state.kpis!.pendingDoctors),
                        const SizedBox(
                          height: 500, // Fixed height or expanded based on layout needs
                          child: DoctorListTable(),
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

  Widget _buildKpiGrid(DoctorKpi kpiData, bool isDesktop, bool isTablet) {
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
                title: 'Tổng số bác sĩ',
                value: kpiData.totalDoctors,
                icon: Icons.medical_services,
                iconColor: AppColors.primary,
                percentageChange: '15',
                isPositive: true,
                delayMs: 0,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: KpiCard(
                title: 'Hồ sơ chờ duyệt',
                value: kpiData.pendingDoctors,
                icon: Icons.pending_actions,
                iconColor: const Color(0xFFD97706),
                percentageChange: '4',
                isPositive: false,
                delayMs: 100,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: KpiCard(
                title: 'Bác sĩ hoạt động',
                value: kpiData.verifiedDoctors,
                icon: Icons.verified,
                iconColor: const Color(0xFF0EA5E9),
                percentageChange: '12',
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
