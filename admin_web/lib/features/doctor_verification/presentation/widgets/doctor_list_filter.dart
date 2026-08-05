import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/doctor_list_provider.dart';
import 'add_doctor_dialog.dart';

class DoctorListFilter extends ConsumerWidget {
  final int pendingCount;
  
  const DoctorListFilter({super.key, required this.pendingCount});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(doctorListProvider);
    final notifier = ref.read(doctorListProvider.notifier);

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 48,
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Tìm theo tên, CCHN...',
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
                _buildMenuItem('all', 'Tất cả', state.currentStatusTab),
                _buildMenuItem('verified', 'Đã duyệt', state.currentStatusTab),
                _buildMenuItem('pending', 'Chờ duyệt', state.currentStatusTab, count: pendingCount),
                _buildMenuItem('rejected', 'Từ chối', state.currentStatusTab),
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
                  builder: (context) => const AddDoctorDialog(),
                );
              },
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Thêm bác sĩ mới', style: TextStyle(fontWeight: FontWeight.bold)),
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

  PopupMenuItem<String> _buildMenuItem(String value, String label, String currentTab, {int? count}) {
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
          if (count != null && count > 0) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFD97706),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$count',
                style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ),
          ]
        ],
      ),
    );
  }
}
