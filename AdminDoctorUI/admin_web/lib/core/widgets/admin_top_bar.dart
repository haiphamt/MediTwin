import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../network/admin_api.dart';
import '../theme/app_colors.dart';

class AdminTopBar extends ConsumerWidget {
  final String title;
  final String subtitle;
  const AdminTopBar({super.key, required this.title, required this.subtitle});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final api = ref.watch(adminApiProvider);
    final wide = MediaQuery.sizeOf(context).width >= 1000;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (wide)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      subtitle,
                      style: const TextStyle(color: AppColors.onSurfaceVariant),
                    ),
                  ),
              ],
            ),
          ),
          if (wide)
            Flexible(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      api.user?['display_name']?.toString() ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      api.user?['email']?.toString() ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: AppColors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ),
          IconButton(
            tooltip: 'Đăng xuất',
            onPressed: api.logout,
            icon: const Icon(Icons.logout_outlined),
          ),
        ],
      ),
    );
  }
}
