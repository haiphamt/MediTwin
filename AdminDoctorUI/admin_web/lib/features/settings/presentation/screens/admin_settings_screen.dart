import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'admin_settings_topics_screen.dart';
import 'admin_settings_profile_screen.dart';
import 'admin_settings_notifications_screen.dart';
import '../providers/settings_provider.dart';

class AdminSettingsScreen extends ConsumerWidget {
  const AdminSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subIndex = ref.watch(settingsSubTabIndexProvider);

    return IndexedStack(
      index: subIndex,
      children: const [
        AdminSettingsTopicsScreen(),
        AdminSettingsProfileScreen(),
        AdminSettingsNotificationsScreen(),
      ],
    );
  }
}
