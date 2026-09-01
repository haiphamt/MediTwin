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
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            )
          : RefreshIndicator(
              onRefresh: () => ref.read(doctorListProvider.notifier).loadData(),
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          DoctorListFilter(
                            pendingCount: state.kpis!.pendingDoctors,
                          ),
                          const SizedBox(height: 520, child: DoctorListTable()),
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
        final cardWidth =
            (constraints.maxWidth - (crossAxisCount - 1) * 20) / crossAxisCount;

        return Wrap(
          spacing: 20,
          runSpacing: 20,
          children: [
            SizedBox(
              width: cardWidth,
              child: KpiCard(
                title: 'Tổng số bác sĩ',
                value: kpiData.totalDoctors,
                icon: Icons.medical_services_rounded,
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
                icon: Icons.pending_actions_rounded,
                iconColor: AppColors.warning,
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
                icon: Icons.verified_rounded,
                iconColor: AppColors.accentTeal,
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
