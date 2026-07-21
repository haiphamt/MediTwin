import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/providers/user_provider.dart';
import '../providers/home_provider.dart';
import '../widgets/medicine_timeline.dart';
import '../widgets/statistic_card.dart';

class HomeDashboardScreen extends ConsumerWidget {
  const HomeDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final remindersAsync = ref.watch(homeRemindersProvider);
    final now = DateTime.now();
    final dateString = 'HÃ´m nay, ${now.day} thÃ¡ng ${now.month}, ${now.year}';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: () async {
          // ignore: unused_result
          ref.refresh(homeRemindersProvider);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Immersive Header + Hero Section combined
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.only(
                      top: MediaQuery.viewPaddingOf(context).top + 24,
                      left: 24,
                      right: 24,
                      bottom: 80,
                    ),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.primary, AppColors.secondary],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(40),
                        bottomRight: Radius.circular(40),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'ChÃ o buá»•i sÃ¡ng, ${ref.watch(userProvider)?.fullName ?? "KhÃ¡ch"}ðŸ‘‹',
                                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    color: AppColors.onPrimary,
                                    height: 1.2,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  dateString,
                                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    color: AppColors.onPrimary.withAlpha(200),
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.onPrimary.withAlpha(50),
                                  ),
                                  child: const Icon(Icons.notifications_outlined, color: AppColors.onPrimary),
                                ),
                                const SizedBox(width: 12),
                                Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.onPrimary.withAlpha(50),
                                  ),
                                  child: const CircleAvatar(
                                    radius: 24,
                                    backgroundColor: AppColors.onPrimary,
                                    child: Icon(Icons.person, color: AppColors.primary, size: 28),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                  
                  // Dashboard Stats - Overlapping the Header
                  Positioned(
                    bottom: -40,
                    left: 24,
                    right: 24,
                    child: Row(
                      children: [
                        const Expanded(
                          child: StatisticCard(
                            title: 'Thuá»‘c sáº¯p háº¿t',
                            value: '2',
                            icon: Icons.medication_rounded,
                            iconColor: AppColors.warning,
                          ),
                        ),
                        const SizedBox(width: 16),
                        const Expanded(
                          child: StatisticCard(
                            title: 'Lá»‹ch khÃ¡m',
                            value: '1',
                            icon: Icons.calendar_month_rounded,
                            iconColor: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 60), // Space for overlapping cards

              // Reminders Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Lá»‹ch uá»‘ng thuá»‘c',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Xem táº¥t cáº£',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              remindersAsync.when(
                data: (reminders) {
                  if (reminders.isEmpty) {
                    return const Center(
                      child: Text('KhÃ´ng cÃ³ lá»‹ch uá»‘ng thuá»‘c nÃ o hÃ´m nay.'),
                    );
                  }
                  return MedicineTimeline(reminders: reminders);
                },
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.0),
                  child: _MedicineTimelineShimmer(),
                ),
                error: (error, stack) => Center(
                  child: Text(
                    'Lá»—i táº£i dá»¯ liá»‡u',
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ),
              ),
              const SizedBox(height: 120), // Extra space for Floating Dock
            ],
          ),
        ),
      ),
    );
  }
}

class _MedicineTimelineShimmer extends StatelessWidget {
  const _MedicineTimelineShimmer();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(
        3,
        (index) => Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Time indicator shimmer
              Container(
                width: 60,
                height: 24,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 16),
              // Card shimmer
              Expanded(
                child: Container(
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
