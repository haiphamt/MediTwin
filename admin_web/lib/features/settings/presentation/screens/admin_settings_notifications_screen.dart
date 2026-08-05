import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/settings_provider.dart';

class AdminSettingsNotificationsScreen extends ConsumerWidget {
  const AdminSettingsNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(notificationsSettingsProvider);

    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLowest,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Cài đặt thông báo',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.onBackground,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Quản lý các thông báo hệ thống dành cho Admin',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          // Content
          Expanded(
            child: state.isLoading && state.settings.isEmpty
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : state.settings.isEmpty
                    ? const Center(child: Text('Không có cài đặt thông báo nào'))
                    : ListView.separated(
                        padding: const EdgeInsets.all(24.0),
                        itemCount: state.settings.length,
                        separatorBuilder: (ctx, idx) => const Divider(),
                        itemBuilder: (context, index) {
                          final setting = state.settings[index];
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        setting.title,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        setting.description,
                                        style: const TextStyle(
                                          color: AppColors.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Switch(
                                  value: setting.isEnabled,
                                  activeTrackColor: AppColors.primary,
                                  onChanged: (val) {
                                    ref.read(notificationsSettingsProvider.notifier).toggleSetting(setting.key, val);
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
