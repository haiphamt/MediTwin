import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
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

    return Column(
      children: [
        Expanded(
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.5)),
            ),
            child: state.doctors.isEmpty 
              ? const Center(child: Text('Không có dữ liệu'))
              : LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minWidth: constraints.maxWidth),
                        child: SingleChildScrollView(
                          child: DataTable(
                            headingRowColor: WidgetStateProperty.all(AppColors.surfaceContainer.withValues(alpha: 0.5)),
                            dataRowMinHeight: 72,
                            dataRowMaxHeight: 72,
                            columns: const [
                              DataColumn(label: Text('Họ tên bác sĩ', style: TextStyle(fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('Chuyên khoa', style: TextStyle(fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('Số CCHN', style: TextStyle(fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('Ngày gửi', style: TextStyle(fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('Trạng thái', style: TextStyle(fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('Thao tác', style: TextStyle(fontWeight: FontWeight.bold))),
                            ],
                            rows: state.doctors.map((doc) => _buildDataRow(context, ref, doc)).toList(),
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
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainer.withValues(alpha: 0.5),
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
            border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.5)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Hiển thị ${state.doctors.length} hồ sơ',
                style: const TextStyle(color: AppColors.onSurfaceVariant, fontSize: 13),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
                    onPressed: state.currentPage > 1 ? () => notifier.setPage(state.currentPage - 1) : null,
                  ),
                  Text('Trang ${state.currentPage}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    onPressed: state.doctors.length == 10 ? () => notifier.setPage(state.currentPage + 1) : null,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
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
                child: Text(doc.fullName.isNotEmpty ? doc.fullName[0] : 'D'),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(doc.fullName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  Text(doc.email, style: const TextStyle(color: AppColors.onSurfaceVariant, fontSize: 12)),
                ],
              ),
            ],
          ),
        ),
        DataCell(Text(doc.specialty, style: const TextStyle(fontWeight: FontWeight.w500))),
        DataCell(Text(doc.licenseNumber, style: const TextStyle(color: AppColors.onSurfaceVariant, fontSize: 13))),
        DataCell(Text(DateFormat('dd/MM/yyyy').format(doc.submittedAt), style: const TextStyle(fontSize: 13))),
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
            tooltip: 'Phê duyệt hồ sơ bác sĩ',
            icon: Icons.check_rounded,
            iconColor: const Color(0xFF137333),
            backgroundColor: const Color(0xFFE6F4EA),
            onTap: () {
              ref.read(doctorListProvider.notifier).approveDoctor(doc.verificationId).then((success) {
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
          const SizedBox(width: 10),
          _buildCircleActionButton(
            tooltip: 'Từ chối hồ sơ bác sĩ',
            icon: Icons.close_rounded,
            iconColor: const Color(0xFFC5221F),
            backgroundColor: const Color(0xFFFCE8E6),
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
          const SizedBox(width: 10),
          _buildCircleActionButton(
            tooltip: 'Xem chi tiết hồ sơ',
            icon: Icons.visibility_outlined,
            iconColor: const Color(0xFF1A73E8),
            backgroundColor: const Color(0xFFE8F0FE),
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => VerificationDetailDialog(request: verificationReq, isReadOnly: false),
              );
            },
          ),
        ],
      );
    } else if (doc.status == 'verified') {
      return _buildCircleActionButton(
        tooltip: 'Xem hồ sơ bác sĩ',
        icon: Icons.visibility_outlined,
        iconColor: const Color(0xFF1A73E8),
        backgroundColor: const Color(0xFFE8F0FE),
        onTap: () {
          showDialog(
            context: context,
            builder: (context) => VerificationDetailDialog(request: verificationReq, isReadOnly: true),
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
            iconColor: const Color(0xFF1A73E8),
            backgroundColor: const Color(0xFFE8F0FE),
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => VerificationDetailDialog(request: verificationReq, isReadOnly: true),
              );
            },
          ),
          const SizedBox(width: 10),
          _buildCircleActionButton(
            tooltip: 'Xem lý do từ chối',
            icon: Icons.info_outline_rounded,
            iconColor: const Color(0xFFB06000),
            backgroundColor: const Color(0xFFFEF7E0),
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  title: Row(
                    children: const [
                      Icon(Icons.report_problem_rounded, color: AppColors.warning),
                      SizedBox(width: 10),
                      Text('Lý do từ chối hồ sơ', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Bác sĩ: ${doc.fullName}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.warning.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
                        ),
                        child: Text(
                          doc.rejectReason ?? 'Chưa nhập lý do cụ thể.',
                          style: const TextStyle(color: AppColors.onSurface, height: 1.4),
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
            ),
            child: Icon(
              icon,
              size: 18,
              color: iconColor,
            ),
          ),
        ),
      ),
    );
  }
}
