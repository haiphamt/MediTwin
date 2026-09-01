import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/colors.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/profile_entities.dart';
import '../providers/profile_provider.dart';

class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileState = ref.watch(profileProvider);
    final settings = profileState.notificationSettings;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: const Text(
          'Cài đặt thông báo',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: AppColors.primary,
        centerTitle: true,
        leading: const Padding(
          padding: EdgeInsets.only(left: 12),
          child: Center(
            child: AppBackButton(variant: AppBackButtonVariant.light),
          ),
        ),
      ),
      body: settings == null
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _buildSectionHeader('TƯƠNG TÁC BỆNH NHÂN'),
                AppCard(
                  borderRadius: 24,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    children: [
                      _buildToggle(
                        title: 'Tin nhắn mới',
                        subtitle:
                            'Nhận thông báo khi bệnh nhân gửi tin nhắn cho bạn',
                        value: settings.newMessages,
                        onChanged: (val) => _updateSetting(
                          ref,
                          settings.copyWith(newMessages: val),
                        ),
                      ),
                      const Divider(
                        height: 1,
                        indent: 20,
                        endIndent: 20,
                        color: AppColors.divider,
                      ),
                      _buildToggle(
                        title: 'Lời mời trò chuyện',
                        subtitle:
                            'Nhận thông báo khi bệnh nhân phản hồi lời mời',
                        value: settings.chatInvitations,
                        onChanged: (val) => _updateSetting(
                          ref,
                          settings.copyWith(chatInvitations: val),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),
                _buildSectionHeader('DIỄN ĐÀN (FORUM)'),
                AppCard(
                  borderRadius: 24,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    children: [
                      _buildToggle(
                        title: 'Câu hỏi mới',
                        subtitle:
                            'Nhận thông báo khi có câu hỏi mới trong chuyên khoa',
                        value: settings.newForumQuestions,
                        onChanged: (val) => _updateSetting(
                          ref,
                          settings.copyWith(newForumQuestions: val),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),
                _buildSectionHeader('HỆ THỐNG'),
                AppCard(
                  borderRadius: 24,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    children: [
                      _buildToggle(
                        title: 'Cập nhật hồ sơ xác minh',
                        subtitle:
                            'Nhận thông báo khi hồ sơ của bạn được xét duyệt',
                        value: settings.verificationUpdates,
                        onChanged: (val) => _updateSetting(
                          ref,
                          settings.copyWith(verificationUpdates: val),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  void _updateSetting(WidgetRef ref, NotificationSettings newSettings) {
    ref.read(profileProvider.notifier).updateNotificationSettings(newSettings);
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: AppColors.textHint,
          letterSpacing: 1.1,
        ),
      ),
    );
  }

  Widget _buildToggle({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 14.5,
          color: AppColors.textPrimary,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
      ),
      value: value,
      activeThumbColor: Colors.white,
      activeTrackColor: AppColors.primary,
      inactiveThumbColor: Colors.white,
      inactiveTrackColor: AppColors.border,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      onChanged: onChanged,
    );
  }
}
