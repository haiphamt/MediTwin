import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/admin_user_repository.dart';
import '../providers/user_list_provider.dart';
import 'user_status_badge.dart';
import 'edit_user_dialog.dart';

class UserListTable extends ConsumerWidget {
  const UserListTable({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(userListProvider);
    final notifier = ref.read(userListProvider.notifier);

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Column(
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              color: Colors.white,
              child: state.users.isEmpty
                  ? const Center(
                      child: Text(
                        'Không có dữ liệu',
                        style: TextStyle(color: AppColors.outline),
                      ),
                    )
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        return SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minWidth: constraints.maxWidth,
                            ),
                            child: SingleChildScrollView(
                              child: DataTable(
                                headingRowColor: WidgetStateProperty.all(
                                  AppColors.surfaceContainerLow,
                                ),
                                dataRowMinHeight: 72,
                                dataRowMaxHeight: 72,
                                columns: const [
                                  DataColumn(
                                    label: Text(
                                      'STT',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.onSurface,
                                      ),
                                    ),
                                  ),
                                  DataColumn(
                                    label: Text(
                                      'Họ và tên',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.onSurface,
                                      ),
                                    ),
                                  ),
                                  DataColumn(
                                    label: Text(
                                      'Email',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.onSurface,
                                      ),
                                    ),
                                  ),
                                  DataColumn(
                                    label: Text(
                                      'Vai trò',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.onSurface,
                                      ),
                                    ),
                                  ),
                                  DataColumn(
                                    label: Text(
                                      'Ngày tham gia',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.onSurface,
                                      ),
                                    ),
                                  ),
                                  DataColumn(
                                    label: Text(
                                      'Trạng thái',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.onSurface,
                                      ),
                                    ),
                                  ),
                                  DataColumn(
                                    label: Text(
                                      'Thao tác',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.onSurface,
                                      ),
                                    ),
                                  ),
                                ],
                                rows: state.users.asMap().entries.map((entry) {
                                  final index = entry.key;
                                  final user = entry.value;
                                  final displayIndex =
                                      (state.currentPage - 1) * 10 + index + 1;
                                  return _buildDataRow(
                                    context,
                                    ref,
                                    displayIndex,
                                    user,
                                  );
                                }).toList(),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
          // Pagination Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              border: Border(
                top: BorderSide(
                  color: AppColors.outlineVariant.withValues(alpha: 0.5),
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Hiển thị ${_getStart(state)} - ${_getEnd(state)} của ${state.totalCount} người dùng',
                  style: const TextStyle(
                    color: AppColors.onSurfaceVariant,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                _buildPaginationControls(state, notifier),
              ],
            ),
          ),
        ],
      ),
    );
  }

  int _getStart(UserListState state) {
    if (state.totalCount == 0) return 0;
    return (state.currentPage - 1) * 10 + 1;
  }

  int _getEnd(UserListState state) {
    int end = state.currentPage * 10;
    return end > state.totalCount ? state.totalCount : end;
  }

  Widget _buildPaginationControls(
    UserListState state,
    UserListNotifier notifier,
  ) {
    int totalPages = (state.totalCount / 10).ceil();
    if (totalPages == 0) totalPages = 1;

    return Row(
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.outlineVariant),
          ),
          child: IconButton(
            icon: const Icon(Icons.chevron_left_rounded, size: 20),
            mouseCursor: SystemMouseCursors.click,
            onPressed: state.currentPage > 1
                ? () => notifier.setPage(state.currentPage - 1)
                : null,
          ),
        ),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.outlineVariant),
          ),
          child: Text(
            'Trang ${state.currentPage} / $totalPages',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: AppColors.primary,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.outlineVariant),
          ),
          child: IconButton(
            icon: const Icon(Icons.chevron_right_rounded, size: 20),
            mouseCursor: SystemMouseCursors.click,
            onPressed: state.currentPage < totalPages
                ? () => notifier.setPage(state.currentPage + 1)
                : null,
          ),
        ),
      ],
    );
  }

  DataRow _buildDataRow(
    BuildContext context,
    WidgetRef ref,
    int index,
    AdminUser user,
  ) {
    String roleDisplay = '';
    Color roleColor = AppColors.onSurfaceVariant;
    if (user.role == 'admin') {
      roleDisplay = 'Quản trị viên';
      roleColor = const Color(0xFFD97706);
    } else if (user.role == 'doctor') {
      roleDisplay = 'Bác sĩ';
      roleColor = AppColors.primary;
    } else {
      roleDisplay = 'Bệnh nhân';
      roleColor = AppColors.accentMint;
    }

    return DataRow(
      cells: [
        DataCell(
          Text(
            index.toString().padLeft(2, '0'),
            style: const TextStyle(
              color: AppColors.outline,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        DataCell(
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundImage: NetworkImage(user.avatarUrl),
                backgroundColor: AppColors.primaryContainer.withValues(
                  alpha: 0.2,
                ),
                child: Text(
                  user.fullName.isNotEmpty ? user.fullName[0] : 'U',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.fullName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: AppColors.onSurface,
                    ),
                  ),
                  Text(
                    'ID: ${user.userId}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.outline,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        DataCell(
          Text(
            user.email,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ),
        DataCell(
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: roleColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              roleDisplay,
              style: TextStyle(
                color: roleColor,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ),
        DataCell(
          Text(
            DateFormat('dd/MM/yyyy').format(user.createdAt),
            style: const TextStyle(fontSize: 13, color: AppColors.outline),
          ),
        ),
        DataCell(UserStatusBadge(status: user.status)),
        DataCell(_buildActions(context, ref, user)),
      ],
    );
  }

  Widget _buildActions(BuildContext context, WidgetRef ref, AdminUser user) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildCircleActionButton(
          tooltip: 'Chỉnh sửa thông tin',
          icon: Icons.edit_outlined,
          iconColor: AppColors.primary,
          backgroundColor: AppColors.pastelBlueBg,
          borderColor: AppColors.pastelBlueBorder,
          onTap: () {
            showDialog(
              context: context,
              builder: (ctx) => EditUserDialog(user: user),
            );
          },
        ),
        const SizedBox(width: 8),
        _buildCircleActionButton(
          tooltip: user.status == 'active' ? 'Khóa tài khoản' : 'Mở khóa',
          icon: user.status == 'active'
              ? Icons.lock_outline_rounded
              : Icons.lock_open_rounded,
          iconColor: user.status == 'active'
              ? AppColors.pastelRoseText
              : AppColors.pastelGreenText,
          backgroundColor: user.status == 'active'
              ? AppColors.pastelRoseBg
              : AppColors.pastelGreenBg,
          borderColor: user.status == 'active'
              ? AppColors.pastelRoseBorder
              : AppColors.pastelGreenBorder,
          onTap: () {
            _showToggleStatusDialog(context, ref, user);
          },
        ),
      ],
    );
  }

  Widget _buildCircleActionButton({
    required String tooltip,
    required IconData icon,
    required Color iconColor,
    required Color backgroundColor,
    Color? borderColor,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          mouseCursor: SystemMouseCursors.click,
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: backgroundColor,
              shape: BoxShape.circle,
              border: borderColor != null
                  ? Border.all(color: borderColor)
                  : null,
            ),
            child: Icon(icon, size: 18, color: iconColor),
          ),
        ),
      ),
    );
  }

  void _showToggleStatusDialog(
    BuildContext context,
    WidgetRef ref,
    AdminUser user,
  ) {
    final isLocking = user.status == 'active';
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          isLocking ? 'Khóa tài khoản người dùng' : 'Mở khóa tài khoản',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        content: Text(
          isLocking
              ? 'Khóa tài khoản sẽ tạm ngưng quyền truy cập của người dùng ${user.fullName}. Bạn có chắc chắn muốn khóa?'
              : 'Mở khóa sẽ khôi phục quyền truy cập vào hệ thống cho người dùng ${user.fullName}.',
          style: const TextStyle(color: AppColors.onSurfaceVariant),
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(ctx),
            style: OutlinedButton.styleFrom(
              enabledMouseCursor: SystemMouseCursors.click,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            ),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              ref
                  .read(userListProvider.notifier)
                  .toggleUserStatus(user.userId, user.status)
                  .then((success) {
                    if (success && ctx.mounted) {
                      Navigator.pop(ctx);
                    }
                  });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: isLocking ? AppColors.error : AppColors.success,
              foregroundColor: Colors.white,
              elevation: 0,
              enabledMouseCursor: SystemMouseCursors.click,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            child: Text(
              isLocking ? 'Khóa ngay' : 'Mở khóa',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
