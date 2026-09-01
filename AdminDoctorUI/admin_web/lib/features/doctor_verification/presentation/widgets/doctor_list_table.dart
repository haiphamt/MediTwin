import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../data/admin_doctor_repository.dart';
import '../../data/models/verification_request_model.dart';
import '../providers/doctor_list_provider.dart';
import 'doctor_status_badge.dart';
import 'reject_reason_dialog.dart';
import 'verification_detail_dialog.dart';
import 'package:intl/intl.dart';

class DoctorListTable extends ConsumerWidget {
  const DoctorListTable({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(doctorListProvider);
    final notifier = ref.read(doctorListProvider.notifier);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLG),
        border: Border.all(color: AppColors.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: AppColors.onBackground.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLG),
        child: Column(
          children: [
            Expanded(
              child: state.doctors.isEmpty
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
                                headingTextStyle: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.onSurfaceVariant,
                                  letterSpacing: 0.3,
                                ),
                                dataRowMinHeight: 68,
                                dataRowMaxHeight: 68,
                                dividerThickness: 1,
                                columns: const [
                                  DataColumn(label: Text('HỌ TÊN BÁC SĨ')),
                                  DataColumn(label: Text('CHUYÊN KHOA')),
                                  DataColumn(label: Text('SỐ CCHN')),
                                  DataColumn(label: Text('NGÀY GỬI')),
                                  DataColumn(label: Text('TRẠNG THÁI')),
                                  DataColumn(label: Text('THAO TÁC')),
                                ],
                                rows: state.doctors
                                    .map(
                                      (doc) => _buildDataRow(context, ref, doc),
                                    )
                                    .toList(),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
            // Pagination Bar
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xxl,
                vertical: AppSpacing.md,
              ),
              decoration: const BoxDecoration(
                color: AppColors.surfaceContainerLow,
                border: Border(
                  top: BorderSide(color: AppColors.outlineVariant),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Hiển thị ${state.doctors.length} hồ sơ',
                    style: const TextStyle(
                      color: AppColors.onSurfaceVariant,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.outlineVariant),
                        ),
                        child: IconButton(
                          icon: const Icon(
                            Icons.chevron_left_rounded,
                            size: 20,
                          ),
                          onPressed: state.currentPage > 1
                              ? () => notifier.setPage(state.currentPage - 1)
                              : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.outlineVariant),
                        ),
                        child: Text(
                          'Trang ${state.currentPage}',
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
                          icon: const Icon(
                            Icons.chevron_right_rounded,
                            size: 20,
                          ),
                          onPressed: state.doctors.length == 10
                              ? () => notifier.setPage(state.currentPage + 1)
                              : null,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  DataRow _buildDataRow(BuildContext context, WidgetRef ref, AdminDoctor doc) {
    return DataRow(
      cells: [
        DataCell(
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundImage: NetworkImage(doc.avatarUrl),
                onBackgroundImageError: (exception, stackTrace) {},
                backgroundColor: AppColors.primaryContainer.withValues(
                  alpha: 0.2,
                ),
                child: Text(
                  doc.fullName.isNotEmpty ? doc.fullName[0] : 'D',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    doc.fullName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: AppColors.onSurface,
                    ),
                  ),
                  Text(
                    doc.email,
                    style: const TextStyle(
                      color: AppColors.outline,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        DataCell(
          Text(
            doc.specialty,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ),
        DataCell(
          Text(
            doc.licenseNumber,
            style: const TextStyle(
              color: AppColors.onSurfaceVariant,
              fontSize: 13,
            ),
          ),
        ),
        DataCell(
          Text(
            DateFormat('dd/MM/yyyy').format(doc.submittedAt),
            style: const TextStyle(fontSize: 13, color: AppColors.outline),
          ),
        ),
        DataCell(DoctorStatusBadge(status: doc.status)),
        DataCell(_buildActions(context, ref, doc)),
      ],
    );
  }

  Widget _buildActions(BuildContext context, WidgetRef ref, AdminDoctor doc) {
    final verificationReq = VerificationRequest(
      id: doc.verificationId,
      name: doc.fullName,
      email: doc.email,
      submittedAt: doc.submittedAt,
      certificateUrl: doc.avatarUrl,
    );

    if (doc.status == 'pending') {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildCircleActionButton(
            tooltip: 'Phê duyệt hồ sơ',
            icon: Icons.check_rounded,
            iconColor: AppColors.pastelGreenText,
            backgroundColor: AppColors.pastelGreenBg,
            borderColor: AppColors.pastelGreenBorder,
            onTap: () {
              ref
                  .read(doctorListProvider.notifier)
                  .approveDoctor(doc.verificationId)
                  .then((success) {
                    if (success && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Đã duyệt hồ sơ bác sĩ thành công!'),
                          behavior: SnackBarBehavior.floating,
                          backgroundColor: AppColors.success,
                        ),
                      );
                    }
                  });
            },
          ),
          const SizedBox(width: 8),
          _buildCircleActionButton(
            tooltip: 'Từ chối hồ sơ',
            icon: Icons.close_rounded,
            iconColor: AppColors.pastelRoseText,
            backgroundColor: AppColors.pastelRoseBg,
            borderColor: AppColors.pastelRoseBorder,
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => RejectReasonDialog(
                  verificationId: doc.verificationId,
                  doctorName: doc.fullName,
                ),
              );
            },
          ),
          const SizedBox(width: 8),
          _buildCircleActionButton(
            tooltip: 'Xem chi tiết hồ sơ',
            icon: Icons.visibility_outlined,
            iconColor: AppColors.primary,
            backgroundColor: AppColors.pastelBlueBg,
            borderColor: AppColors.pastelBlueBorder,
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => VerificationDetailDialog(
                  request: verificationReq,
                  isReadOnly: false,
                ),
              );
            },
          ),
        ],
      );
    } else if (doc.status == 'verified') {
      return _buildCircleActionButton(
        tooltip: 'Xem hồ sơ bác sĩ',
        icon: Icons.visibility_outlined,
        iconColor: AppColors.primary,
        backgroundColor: AppColors.pastelBlueBg,
        borderColor: AppColors.pastelBlueBorder,
        onTap: () {
          showDialog(
            context: context,
            builder: (context) => VerificationDetailDialog(
              request: verificationReq,
              isReadOnly: true,
            ),
          );
        },
      );
    } else if (doc.status == 'rejected') {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildCircleActionButton(
            tooltip: 'Xem hồ sơ bác sĩ',
            icon: Icons.visibility_outlined,
            iconColor: AppColors.primary,
            backgroundColor: AppColors.pastelBlueBg,
            borderColor: AppColors.pastelBlueBorder,
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => VerificationDetailDialog(
                  request: verificationReq,
                  isReadOnly: true,
                ),
              );
            },
          ),
          const SizedBox(width: 8),
          _buildCircleActionButton(
            tooltip: 'Xem lý do từ chối',
            icon: Icons.info_outline_rounded,
            iconColor: AppColors.pastelAmberText,
            backgroundColor: AppColors.pastelAmberBg,
            borderColor: AppColors.pastelAmberBorder,
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  title: Row(
                    children: const [
                      Icon(
                        Icons.report_problem_rounded,
                        color: AppColors.warning,
                      ),
                      SizedBox(width: 10),
                      Text(
                        'Lý do từ chối hồ sơ',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bác sĩ: ${doc.fullName}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.pastelAmberBg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.pastelAmberBorder,
                          ),
                        ),
                        child: Text(
                          doc.rejectReason ?? 'Chưa nhập lý do cụ thể.',
                          style: const TextStyle(
                            color: AppColors.onSurface,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Đóng'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      );
    }
    return const SizedBox();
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
}
