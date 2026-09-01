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
      margin: const EdgeInsets.only(bottom: 20),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: AppColors.outlineVariant.withValues(alpha: 0.8),
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0F172A).withValues(alpha: 0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                decoration: const InputDecoration(
                  hintText: 'Tìm theo tên bác sĩ, số CCHN hoặc chuyên khoa...',
                  hintStyle: TextStyle(fontSize: 13, color: AppColors.outline),
                  border: InputBorder.none,
                  prefixIcon: Padding(
                    padding: EdgeInsets.only(left: 16, right: 10),
                    child: Icon(
                      Icons.search_rounded,
                      size: 20,
                      color: AppColors.outline,
                    ),
                  ),
                  prefixIconConstraints: BoxConstraints(
                    minWidth: 0,
                    minHeight: 0,
                  ),
                  contentPadding: EdgeInsets.only(
                    top: 14,
                    bottom: 14,
                    right: 16,
                  ),
                ),
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.onSurface,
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
              color: Colors.white,
              border: Border.all(
                color: AppColors.outlineVariant.withValues(alpha: 0.8),
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: PopupMenuButton<String>(
              tooltip: 'Lọc trạng thái',
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              icon: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8.0),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.tune_rounded,
                      size: 18,
                      color: AppColors.onSurfaceVariant,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Bộ lọc',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 16,
                      color: AppColors.outline,
                    ),
                  ],
                ),
              ),
              onSelected: (val) => notifier.setFilter(val),
              itemBuilder: (context) => [
                _buildMenuItem(
                  'all',
                  'Tất cả trạng thái',
                  state.currentStatusTab,
                ),
                _buildMenuItem('verified', 'Đã duyệt', state.currentStatusTab),
                _buildMenuItem(
                  'pending',
                  'Chờ duyệt',
                  state.currentStatusTab,
                  count: pendingCount,
                ),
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
              icon: const Icon(Icons.add_rounded, size: 20),
              label: const Text(
                'Thêm bác sĩ mới',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 22),
              ),
            ),
          ),
        ],
      ),
    );
  }

  PopupMenuItem<String> _buildMenuItem(
    String value,
    String label,
    String currentTab, {
    int? count,
  }) {
    return PopupMenuItem<String>(
      value: value,
      child: Row(
        children: [
          Icon(
            currentTab == value
                ? Icons.check_circle_rounded
                : Icons.circle_outlined,
            color: currentTab == value ? AppColors.primary : AppColors.outline,
            size: 18,
          ),
          const SizedBox(width: 10),
          Text(
            label,
            style: TextStyle(
              color: currentTab == value
                  ? AppColors.primary
                  : AppColors.onSurface,
              fontWeight: currentTab == value
                  ? FontWeight.bold
                  : FontWeight.normal,
              fontSize: 13,
            ),
          ),
          if (count != null && count > 0) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.warning,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$count',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
