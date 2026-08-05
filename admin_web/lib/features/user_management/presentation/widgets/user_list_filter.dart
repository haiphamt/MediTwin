import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/user_list_provider.dart';
import 'add_user_dialog.dart';

class UserListFilter extends ConsumerWidget {
  const UserListFilter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(userListProvider);
    final notifier = ref.read(userListProvider.notifier);

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 48,
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Tìm tên, email, ID...',
                  hintStyle: const TextStyle(fontSize: 14, color: AppColors.outline),
                  prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.onSurfaceVariant),
                  contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                  filled: true,
                  fillColor: AppColors.surfaceContainerLow,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.outlineVariant),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.outlineVariant),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.primary),
                  ),
                ),
                onChanged: (val) {
                  notifier.setSearchQuery(val);
                },
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            height: 48,
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.outlineVariant),
              borderRadius: BorderRadius.circular(12),
            ),
            child: PopupMenuButton<String>(
              tooltip: 'Lọc trạng thái',
              icon: const Icon(Icons.filter_list, size: 20, color: AppColors.onSurfaceVariant),
              onSelected: (val) => notifier.setFilter(val),
              itemBuilder: (context) => [
                _buildMenuItem('all', 'Tất cả', state.currentTab),
                _buildMenuItem('active', 'Đang hoạt động', state.currentTab),
                _buildMenuItem('disabled', 'Vô hiệu hóa', state.currentTab),
                _buildMenuItem('verified', 'Đã xác thực', state.currentTab),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => const AddUserDialog(),
                );
              },
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Thêm người dùng mới', style: TextStyle(fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20),
              ),
            ),
          ),
        ],
      ),
    );
  }

  PopupMenuItem<String> _buildMenuItem(String value, String label, String currentTab) {
    return PopupMenuItem<String>(
      value: value,
      child: Row(
        children: [
          Icon(
            currentTab == value ? Icons.check_circle : Icons.circle_outlined,
            color: currentTab == value ? AppColors.primary : AppColors.outline,
            size: 18,
          ),
          const SizedBox(width: 8),
          Text(label, style: TextStyle(
            color: currentTab == value ? AppColors.primary : AppColors.onSurface,
            fontWeight: currentTab == value ? FontWeight.bold : FontWeight.normal,
          )),
        ],
      ),
    );
  }
}
