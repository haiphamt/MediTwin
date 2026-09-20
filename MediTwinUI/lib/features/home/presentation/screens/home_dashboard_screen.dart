import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/providers/app_settings_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/providers/user_provider.dart';
import '../providers/home_provider.dart';
import '../providers/notification_provider.dart';
import '../widgets/medicine_timeline.dart';
import '../widgets/mood_tracker_section.dart';
import '../widgets/upcoming_schedule_section.dart';
import '../widgets/ai_assistant_card.dart';
import '../widgets/add_new_bottom_sheet.dart';

class HomeDashboardScreen extends ConsumerWidget {
  const HomeDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final remindersAsync = ref.watch(homeRemindersProvider);
    final user = ref.watch(userProvider);
    final locale = ref.watch(appLocaleProvider);
    final l10n = AppLocalizations.of(context);
    final now = DateTime.now();

    final dateString = locale.languageCode == 'vi'
        ? 'Hôm nay, ${now.day} tháng ${now.month}, ${now.year}'
        : DateFormat('EEEE, MMM d, yyyy').format(now);

    return Scaffold(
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
              Container(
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
                    Padding(
                      padding: EdgeInsets.only(
                        top: MediaQuery.viewPaddingOf(context).top + 24,
                        left: 24,
                        right: 24,
                        bottom: 56, // Extra padding at bottom for overlap
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n?.welcomeBack(
                                        user?.fullName ?? (l10n.guest),
                                      ) ??
                                      'Chào buổi sáng, ${user?.fullName ?? "Khách"}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                        color: AppColors.onPrimary,
                                        height: 1.2,
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  dateString,
                                  style: Theme.of(context).textTheme.bodyLarge
                                      ?.copyWith(
                                        color: AppColors.onPrimary.withAlpha(
                                          200,
                                        ),
                                      ),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              Semantics(
                                button: true,
                                label: l10n?.notifications ?? 'Thông báo',
                                child: GestureDetector(
                                  onTap: () => _showNotifications(context),
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.onPrimary.withAlpha(50),
                                    ),
                                    child: const Icon(
                                      Icons.notifications_outlined,
                                      color: AppColors.onPrimary,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Semantics(
                                button: true,
                                label: l10n?.profileTitle ?? 'Hồ sơ cá nhân',
                                child: GestureDetector(
                                  onTap: () {
                                    context.push('/profile');
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(2),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.onPrimary.withAlpha(50),
                                    ),
                                    child: CircleAvatar(
                                      radius: 24,
                                      backgroundColor: AppColors.onPrimary,
                                      backgroundImage:
                                          (user?.avatarUrl.isNotEmpty ?? false)
                                          ? (user!.avatarUrl.startsWith(
                                                      'http',
                                                    ) ||
                                                    user.avatarUrl.startsWith(
                                                      'blob:',
                                                    ) ||
                                                    kIsWeb)
                                                ? NetworkImage(user.avatarUrl)
                                                : FileImage(
                                                        File(user.avatarUrl),
                                                      )
                                                      as ImageProvider
                                          : null,
                                      child: (user?.avatarUrl.isEmpty ?? true)
                                          ? const Icon(
                                              Icons.person,
                                              color: AppColors.primary,
                                              size: 28,
                                            )
                                          : null,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Dashboard Stats - Overlapping the Header safely
              Transform.translate(
                offset: const Offset(0, -32),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      const MoodTrackerSection(),
                      const SizedBox(height: 14),
                      // Adherence & Streak Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.border.withValues(alpha: 0.8),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.04),
                              blurRadius: 12,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF97316).withValues(alpha: 0.12),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Text('🔥', style: TextStyle(fontSize: 18)),
                                    ),
                                    const SizedBox(width: 10),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Chuỗi 7 ngày',
                                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        const Text(
                                          'Uống đúng giờ',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.success.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.check_circle_outline_rounded,
                                        size: 14,
                                        color: AppColors.success,
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        '92% Tuân thủ',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.success,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: 0.92,
                                backgroundColor: AppColors.background,
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  AppColors.primary,
                                ),
                                minHeight: 6,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Reminders Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        l10n?.todayReminders ?? 'Lịch uống thuốc',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    remindersAsync.when(
                      data: (reminders) => Text(
                        '(${reminders.length})',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                          fontSize: 16,
                        ),
                      ),
                      loading: () => const SizedBox(),
                      error: (_, _) => const SizedBox(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              remindersAsync.when(
                data: (reminders) {
                  if (reminders.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Text(
                          l10n?.emptyReminders ??
                              'Không có lịch uống thuốc nào hôm nay.',
                        ),
                      ),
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
                    l10n?.errorLoadingData ?? 'Lỗi tải dữ liệu',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const UpcomingScheduleSection(),
              const SizedBox(height: 24),
              const AiAssistantCard(),
              const SizedBox(height: 120), // Extra space for Floating Dock
            ],
          ),
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 72.0),
        child: FloatingActionButton.extended(
          heroTag: 'home_add_fab',
          onPressed: () {
            showModalBottomSheet(
              context: context,
              backgroundColor: Theme.of(context).colorScheme.surface,
              isScrollControlled: true,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              builder: (context) => const AddNewBottomSheet(),
            );
          },
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 4,
          icon: const Icon(Icons.add_rounded, size: 22),
          label: Text(
            l10n?.add ?? 'Thêm mới',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  void _showNotifications(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: theme.colorScheme.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Consumer(
          builder: (context, ref, child) {
            final notifications = ref.watch(notificationProvider);
            final notifier = ref.read(notificationProvider.notifier);

            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 24.0,
                  right: 24.0,
                  top: 24.0,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 24.0,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            l10n?.notifications ?? 'Thông báo',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Row(
                          children: [
                            if (notifications.any((n) => !n.isRead))
                              TextButton(
                                onPressed: () => notifier.markAllAsRead(),
                                child: Text(
                                  l10n?.readAll ?? 'Đọc hết',
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ),
                            IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Flexible(
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (notifications.isEmpty)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 32.0,
                                ),
                                child: Center(
                                  child: Text(
                                    l10n?.noNotifications ??
                                        'Không có thông báo nào',
                                  ),
                                ),
                              )
                            else
                              ...notifications.map((notif) {
                                final timeStr =
                                    '${notif.time.hour.toString().padLeft(2, '0')}:${notif.time.minute.toString().padLeft(2, '0')}';
                                return ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    vertical: 4,
                                  ),
                                  onTap: () {
                                    notifier.markAsRead(notif.id);
                                    Navigator.pop(context);
                                    if (notif.routeExtra != null) {
                                      context.push(
                                        notif.routePath,
                                        extra: notif.routeExtra,
                                      );
                                    } else {
                                      context.push(notif.routePath);
                                    }
                                  },
                                  leading: Badge(
                                    isLabelVisible: !notif.isRead,
                                    child: Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: notif.color.withAlpha(25),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        notif.icon,
                                        color: notif.color,
                                      ),
                                    ),
                                  ),
                                  title: Text(
                                    notif.title,
                                    style: TextStyle(
                                      fontWeight: notif.isRead
                                          ? FontWeight.normal
                                          : FontWeight.bold,
                                      color: notif.isRead
                                          ? AppColors.textSecondary
                                          : AppColors.textPrimary,
                                    ),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(height: 4),
                                      Text(notif.body),
                                      const SizedBox(height: 4),
                                      Text(
                                        timeStr,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: AppColors.textSecondary,
                                            ),
                                      ),
                                    ],
                                  ),
                                  trailing: IconButton(
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      size: 20,
                                      color: AppColors.textSecondary,
                                    ),
                                    onPressed: () =>
                                        notifier.deleteNotification(notif.id),
                                  ),
                                );
                              }),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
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
