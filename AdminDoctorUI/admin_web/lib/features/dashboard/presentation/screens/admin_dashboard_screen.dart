import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../data/admin_dashboard_repository.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/registration_chart.dart';
import '../widgets/recent_doctor_list.dart';
import '../widgets/kpi_card.dart';

class AdminDashboardScreen extends ConsumerStatefulWidget {
  final VoidCallback? onNavigateToDoctors;
  final ValueChanged<int>? onNavigateToTab;
  const AdminDashboardScreen({
    super.key,
    this.onNavigateToDoctors,
    this.onNavigateToTab,
  });

  @override
  ConsumerState<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  @override
  Widget build(BuildContext context) {
    final sw = MediaQuery.of(context).size.width;
    final isDesktop = sw >= 1150;
    final state = ref.watch(dashboardProvider);

    if (state.isLoading && state.kpiData == null) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: CircularProgressIndicator(
            color: AppColors.primary,
            strokeWidth: 2.5,
          ),
        ),
      );
    }

    if (state.error != null && state.kpiData == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: _buildErrorState(state.error!)),
      );
    }

    final kpi = state.kpiData;

    final headerWidget = Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xxl,
        AppSpacing.xl,
        AppSpacing.xxl,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Xin chào, Admin MediTwin 👋',
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.onSurface,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Có ${kpi?.pendingDoctors ?? 3} hồ sơ bác sĩ đang chờ xét duyệt trong hôm nay.',
            style: const TextStyle(color: AppColors.outline, fontSize: 13),
          ),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: () => ref.read(dashboardProvider.notifier).loadData(),
        color: AppColors.primary,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              headerWidget,
              const SizedBox(height: AppSpacing.xl),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
                child: _buildKpiRow(kpi, isDesktop),
              ),
              const SizedBox(height: AppSpacing.xxl),

              // Bento Grid: 2 Columns Layout
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
                child: Column(
                  children: [
                    if (isDesktop)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Left Column: Chart & Recent Doctor List
                          Expanded(
                            flex: 7,
                            child: Column(
                              children: [
                                RegistrationChart(
                                  data: state.dailyRegistrations,
                                ),
                                const SizedBox(height: AppSpacing.xxl),
                                RecentDoctorList(
                                  doctors: state.recentDoctors,
                                  onNavigateToDoctors:
                                      widget.onNavigateToDoctors,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xxl),

                          // Right Column: Priority Tasks + System Activity + Forum Stats
                          Expanded(
                            flex: 5,
                            child: Column(
                              children: [
                                _buildPriorityTasksCard(),
                                const SizedBox(height: AppSpacing.xxl),
                                _buildSystemActivityCard(),
                              ],
                            ),
                          ),
                        ],
                      )
                    else
                      Column(
                        children: [
                          RegistrationChart(data: state.dailyRegistrations),
                          const SizedBox(height: AppSpacing.xl),
                          _buildPriorityTasksCard(),
                          const SizedBox(height: AppSpacing.xl),
                          _buildSystemActivityCard(),
                          const SizedBox(height: AppSpacing.xl),
                          RecentDoctorList(
                            doctors: state.recentDoctors,
                            onNavigateToDoctors: widget.onNavigateToDoctors,
                          ),
                        ],
                      ),
                    const SizedBox(height: AppSpacing.x3l),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── KPI Row ───────────────────────────────────────────────────────────
  Widget _buildKpiRow(KpiData? kpi, bool isDesktop) {
    final totalDocs = kpi?.totalDoctors ?? 124;
    final totalUsers = kpi?.totalUsers ?? 1450;
    final pending = kpi?.pendingDoctors ?? 3;
    final forum = kpi?.totalPosts ?? 382;

    return LayoutBuilder(
      builder: (context, constraints) {
        final count = isDesktop ? 4 : 2;
        final w = (constraints.maxWidth - (count - 1) * AppSpacing.lg) / count;
        return Wrap(
          spacing: AppSpacing.lg,
          runSpacing: AppSpacing.lg,
          children: [
            SizedBox(
              width: w,
              child: KpiCard(
                title: 'Tổng bác sĩ',
                value: totalDocs,
                icon: Icons.medical_services_outlined,
                iconColor: AppColors.primary,
                percentageChange: '15',
                isPositive: true,
                onTap: widget.onNavigateToDoctors,
              ),
            ),
            SizedBox(
              width: w,
              child: KpiCard(
                title: 'Người dùng hệ thống',
                value: totalUsers,
                icon: Icons.people_outline_rounded,
                iconColor: AppColors.accentTeal,
                percentageChange: '5.2',
                isPositive: true,
                delayMs: 80,
              ),
            ),
            SizedBox(
              width: w,
              child: KpiCard(
                title: 'Hồ sơ chờ duyệt',
                value: pending,
                icon: Icons.pending_actions_outlined,
                iconColor: AppColors.warning,
                percentageChange: '3',
                isPositive: false,
                delayMs: 160,
                onTap: widget.onNavigateToDoctors,
              ),
            ),
            SizedBox(
              width: w,
              child: KpiCard(
                title: 'Bài viết diễn đàn',
                value: forum,
                icon: Icons.forum_outlined,
                iconColor: AppColors.accentMint,
                percentageChange: '12',
                isPositive: true,
                delayMs: 240,
              ),
            ),
          ],
        );
      },
    );
  }

  // ── Priority Tasks Card ───────────────────────────────────────────────
  Widget _buildPriorityTasksCard() {
    return _AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.assignment_late_outlined,
                    color: AppColors.primary,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Tác vụ ưu tiên cần xử lý',
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onSurface,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.warningContainer,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                ),
                child: const Text(
                  '2 tác vụ',
                  style: TextStyle(
                    color: AppColors.warning,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),

          // Task Item 1: Pending Doctors
          _buildTaskItem(
            icon: Icons.verified_user_outlined,
            iconColor: AppColors.warning,
            bgColor: AppColors.warningContainer,
            title: '3 Hồ sơ Bác sĩ mới',
            subtitle: 'Cần đối chiếu số Chứng chỉ hành nghề (CCHN)',
            actionLabel: 'Duyệt ngay',
            onTap: widget.onNavigateToDoctors,
          ),
          const SizedBox(height: AppSpacing.md),

          // Task Item 2: Forum Reports
          _buildTaskItem(
            icon: Icons.report_problem_outlined,
            iconColor: AppColors.error,
            bgColor: AppColors.errorContainer,
            title: '2 Báo cáo vi phạm Forum',
            subtitle: 'Bị người dùng báo cáo vi phạm quy chuẩn cộng đồng',
            actionLabel: 'Kiểm duyệt',
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildTaskItem({
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String title,
    required String subtitle,
    required String actionLabel,
    VoidCallback? onTap,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMD),
        border: Border.all(
          color: AppColors.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(AppSpacing.radiusSM),
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.outline,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: onTap,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryMuted,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSM),
                ),
                child: Text(
                  actionLabel,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 11.5,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── System Activity Card ──────────────────────────────────────────────
  Widget _buildSystemActivityCard() {
    final activities = [
      {
        'icon': Icons.person_add_rounded,
        'color': AppColors.primary,
        'bg': AppColors.primaryMuted,
        'title': 'Bác sĩ mới đăng ký',
        'sub': 'BS. Nguyễn Văn A · Tim mạch',
        'time': '5 phút trước',
        'isNew': true,
      },
      {
        'icon': Icons.verified_rounded,
        'color': AppColors.success,
        'bg': AppColors.successContainer,
        'title': 'Hồ sơ được xét duyệt',
        'sub': 'BS. Trần Thị B · Nhi khoa',
        'time': '32 phút trước',
        'isNew': false,
      },
      {
        'icon': Icons.flag_rounded,
        'color': AppColors.error,
        'bg': AppColors.errorContainer,
        'title': 'Báo cáo vi phạm mới',
        'sub': 'Bài viết spam · Forum',
        'time': '1 giờ trước',
        'isNew': true,
      },
      {
        'icon': Icons.lock_person_rounded,
        'color': AppColors.warning,
        'bg': AppColors.warningContainer,
        'title': 'Tài khoản bị khóa',
        'sub': 'user_spam_01@gmail.com',
        'time': '2 giờ trước',
        'isNew': false,
      },
    ];
    return _AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.timeline_rounded, color: AppColors.primary, size: 18),
              SizedBox(width: 8),
              Text(
                'Hoạt động gần đây',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: activities.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final a = activities[i];
              return Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: a['bg'] as Color,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSM),
                    ),
                    child: Icon(
                      a['icon'] as IconData,
                      color: a['color'] as Color,
                      size: 17,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          a['title'] as String,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.onSurface,
                          ),
                        ),
                        Text(
                          a['sub'] as String,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.outline,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        a['time'] as String,
                        style: const TextStyle(
                          fontSize: 10.5,
                          color: AppColors.outline,
                        ),
                      ),
                      if (a['isNew'] as bool) ...[
                        const SizedBox(height: 3),
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: AppColors.error,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.x3l),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLG),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: AppColors.error,
            size: 44,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Không thể tải dữ liệu: $error',
            style: const TextStyle(color: AppColors.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.xl),
          ElevatedButton.icon(
            onPressed: () => ref.read(dashboardProvider.notifier).loadData(),
            icon: const Icon(Icons.refresh_rounded, size: 16),
            label: const Text('Thử lại'),
          ),
        ],
      ),
    );
  }
}

// ── Shared Card Shell ─────────────────────────────────────────────────
class _AppCard extends StatelessWidget {
  final Widget child;
  const _AppCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLG),
        border: Border.all(color: AppColors.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: AppColors.onBackground.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }
}
