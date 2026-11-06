import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/adherence_provider.dart';
import 'streak_pet_badge_widget.dart';

class AdherenceStreakCard extends ConsumerWidget {
  const AdherenceStreakCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(adherenceProvider);
    return summary.when(
      skipLoadingOnRefresh: false,
      data: (data) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StreakPetBadgeWidget(
            streakDays: data.currentStreak,
            hasMissedDoseToday: data.hasMissedDoseToday,
          ),
          const SizedBox(height: 6),
          Text(
            'Kỷ lục: ${data.longestStreak} ngày · '
            '${data.isLocal ? (data.hasPendingChanges ? 'Trên máy · chờ đồng bộ' : 'Dữ liệu trên máy') : 'Đã đồng bộ'}',
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
          Text(
            'Đủ các cữ trong ngày để cộng chuỗi; ngày không có lịch không cộng, không ngắt chuỗi.',
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
      loading: () => const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) => Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          const Text('Chưa tải được chuỗi uống thuốc.'),
          TextButton(
            onPressed: () => ref.invalidate(adherenceProvider),
            child: const Text('Thử lại'),
          ),
        ],
      ),
    );
  }
}
