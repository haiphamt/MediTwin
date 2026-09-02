import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../health_profile/presentation/providers/health_profile_provider.dart';
import '../../../health_profile/presentation/widgets/vitals_summary_card.dart';

class ProfileBottomSheet extends ConsumerWidget {
  const ProfileBottomSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider);
    final profileAsync = ref.watch(healthProfileProvider);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 16, left: 24, right: 24, bottom: 40),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 24),
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Basic Info
          CircleAvatar(
            radius: 40,
            backgroundColor: AppColors.primary,
            backgroundImage: (user?.avatarUrl.isNotEmpty ?? false)
                ? (user!.avatarUrl.startsWith('http') ||
                          user.avatarUrl.startsWith('blob:') ||
                          kIsWeb)
                      ? NetworkImage(user.avatarUrl)
                      : FileImage(File(user.avatarUrl)) as ImageProvider
                : null,
            child: (user?.avatarUrl.isEmpty ?? true)
                ? const Icon(Icons.person, color: AppColors.onPrimary, size: 48)
                : null,
          ),
          const SizedBox(height: 16),
          Text(
            user?.name ?? 'Người dùng',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Thành viên cao cấp',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 32),

          // Vitals (Chỉ số cơ thể)
          profileAsync.when(
            data: (profile) => VitalsSummaryCard(profile: profile),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, stack) => const Center(child: Text('Lỗi tải dữ liệu')),
          ),
        ],
      ),
    );
  }
}
