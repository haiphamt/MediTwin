import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/shared_widgets/offline_banner_wrapper.dart';
import '../providers/doctor_connection_provider.dart' as doc_conn;

// ============================================================
// DoctorProfileScreen
//
// Displays only real data from DoctorModel.
// NO fake ratings, reviews, patient count, or statistics.
// CTA buttons reflect exact connection state.
// ============================================================
class DoctorProfileScreen extends ConsumerWidget {
  final String doctorId;
  final String doctorName;
  final String specialty;

  const DoctorProfileScreen({
    super.key,
    required this.doctorId,
    required this.doctorName,
    required this.specialty,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    // Watch so the screen rebuilds when connection state changes
    ref.watch(doc_conn.doctorConnectionProvider);
    final connNotifier = ref.read(doc_conn.doctorConnectionProvider.notifier);

    final doc = connNotifier.getDoctor(doctorId);
    final conn = connNotifier.getConnection(doctorId);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Hồ sơ Bác sĩ'),
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded,
              color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        titleTextStyle: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
      body: OfflineBannerWrapper(
        child: SafeArea(
          child: SingleChildScrollView(
          padding:
              const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Identity block ─────────────────────────
              Center(
                child: Column(
                  children: [
                    // Avatar (initials)
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: AppColors.accent,
                      child: Text(
                        doc.avatar,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Name + verified badge
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            doc.name,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (doc.isVerified) ...[
                          const SizedBox(width: 6),
                          const Icon(Icons.verified_rounded,
                              color: AppColors.primary, size: 18),
                        ],
                      ],
                    ),

                    if (doc.isVerified) ...[
                      const SizedBox(height: 4),
                      const Text(
                        '✓ Bác sĩ đã xác minh',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],

                    const SizedBox(height: 6),
                    Text(
                      doc.specialty,
                      style: theme.textTheme.bodyLarge?.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500),
                    ),

                    if (doc.hospital.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        doc.hospital,
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // ── Verification block ─────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.shield_outlined,
                        color: AppColors.primary, size: 18),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Thông tin xác minh',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            doc.verifiedInfo,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // ── Bio ────────────────────────────────────
              const Text(
                'Giới thiệu',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                doc.bio,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: AppColors.textSecondary, height: 1.55),
              ),

              const SizedBox(height: 20),

              // ── Expertise ──────────────────────────────
              const Text(
                'Lĩnh vực chuyên môn',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                doc.expertise,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: AppColors.textSecondary, height: 1.55),
              ),

              const SizedBox(height: 36),

              // ── CTA Buttons (state-driven) ─────────────
              _buildCTA(context, ref, conn, connNotifier),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    ));
  }

  Widget _buildCTA(
    BuildContext context,
    WidgetRef ref,
    doc_conn.DoctorConnection conn,
    doc_conn.DoctorConnectionNotifier connNotifier,
  ) {
    switch (conn.state) {
      // ─ ACTIVE: Chat + Manage Permissions ────────
      case doc_conn.DoctorConnectionStatus.active:
        return Column(
          children: [
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () {
                  context.push('/chat', extra: {
                    'doctorId': doctorId,
                    'title': doctorName,
                    'isGroup': false,
                  });
                },
                icon: const Icon(Icons.chat_outlined, size: 18),
                label: const Text('Nhắn tin'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.onPrimary,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                onPressed: () =>
                    _showConsentSheet(context, ref, connNotifier, isEdit: true),
                icon: const Icon(Icons.tune_rounded, size: 18),
                label: const Text('Quản lý quyền chia sẻ'),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.primary),
                  foregroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
          ],
        );

      // ─ REQUESTED: Pending + Cancel ──────────────
      case doc_conn.DoctorConnectionStatus.requested:
        return Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.warning.withAlpha(18),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.warning.withAlpha(80)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.warning.withAlpha(220),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Flexible(
                    child: Text(
                      'Đang chờ bác sĩ xác nhận…',
                      style: TextStyle(
                        color: AppColors.warning,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton(
                onPressed: () {
                  connNotifier.cancelRequest(doctorId);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Đã hủy yêu cầu kết nối')),
                  );
                },
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.error),
                  foregroundColor: AppColors.error,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Hủy yêu cầu'),
              ),
            ),
          ],
        );

      // ─ BLOCKED: No action ────────────────────────
      case doc_conn.DoctorConnectionStatus.blocked:
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 16),
          decoration: BoxDecoration(
            color: AppColors.border.withAlpha(80),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.block_rounded,
                  color: AppColors.textSecondary, size: 16),
              SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Không khả dụng',
                  style: TextStyle(
                      color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        );

      // ─ NONE / REJECTED / REVOKED: Connect / Reconnect ──
      case doc_conn.DoctorConnectionStatus.none:
        return SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: () =>
                _showConsentSheet(context, ref, connNotifier, isEdit: false),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.onPrimary,
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Kết nối với bác sĩ'),
          ),
        );

      case doc_conn.DoctorConnectionStatus.rejected:
        return Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.error.withAlpha(18),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.error.withAlpha(80)),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline_rounded, color: AppColors.error, size: 16),
                  SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Yêu cầu kết nối đã bị từ chối',
                      style: TextStyle(
                        color: AppColors.error,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () =>
                    _showConsentSheet(context, ref, connNotifier, isEdit: false),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.onPrimary,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Kết nối lại'),
              ),
            ),
          ],
        );

      case doc_conn.DoctorConnectionStatus.revoked:
        return Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.border.withAlpha(80),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.info_outline_rounded, color: AppColors.textSecondary, size: 16),
                  SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Đã kết thúc kết nối',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                onPressed: () {
                  context.push('/chat', extra: {
                    'doctorId': doctorId,
                    'title': doctorName,
                    'isGroup': false,
                  });
                },
                icon: const Icon(Icons.history_rounded, size: 18),
                label: const Text('Xem lịch sử nhắn tin'),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.primary),
                  foregroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
          ],
        );
    }
  }

  // ─────────────────────────────────────────────
  // Consent bottom sheet
  // Patient sees and controls 4 permission categories.
  // All start OFF by default on new connection.
  // ─────────────────────────────────────────────
  void _showConsentSheet(
    BuildContext context,
    WidgetRef ref,
    doc_conn.DoctorConnectionNotifier connNotifier, {
    required bool isEdit,
  }) {
    final conn = connNotifier.getConnection(doctorId);

    bool shareProfile = isEdit ? conn.permissions.shareProfile : false;
    bool shareMedications = isEdit ? conn.permissions.shareMedications : false;
    bool shareAdherence = isEdit ? conn.permissions.shareAdherence : false;
    bool shareMetrics = isEdit ? conn.permissions.shareMetrics : false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheet) {
            return Padding(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Handle
                    Center(
                      child: Container(
                        width: 32,
                        height: 3,
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    Text(
                      isEdit
                          ? 'Quản lý quyền chia sẻ'
                          : 'Yêu cầu kết nối & Quyền truy cập',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Bạn kiểm soát hoàn toàn những thông tin bác sĩ có thể xem. Bác sĩ không mặc định có quyền truy cập dữ liệu của bạn.',
                      style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                          height: 1.5),
                    ),
                    const SizedBox(height: 20),

                    _consentTile(
                      title: 'Hồ sơ sức khỏe cơ bản',
                      subtitle: 'Họ tên, tuổi, số điện thoại và email.',
                      value: shareProfile,
                      onChanged: (v) => setSheet(() => shareProfile = v),
                    ),
                    const Divider(height: 1),
                    _consentTile(
                      title: 'Thuốc đang sử dụng',
                      subtitle:
                          'Danh sách thuốc và liều lượng trong tủ thuốc.',
                      value: shareMedications,
                      onChanged: (v) => setSheet(() => shareMedications = v),
                    ),
                    const Divider(height: 1),
                    _consentTile(
                      title: 'Lịch sử uống thuốc',
                      subtitle: 'Lịch báo uống và tỷ lệ tuân thủ thực tế.',
                      value: shareAdherence,
                      onChanged: (v) => setSheet(() => shareAdherence = v),
                    ),
                    const Divider(height: 1),
                    _consentTile(
                      title: 'Chỉ số sức khỏe',
                      subtitle:
                          'Chiều cao, cân nặng và chỉ số khối cơ thể (BMI).',
                      value: shareMetrics,
                      onChanged: (v) => setSheet(() => shareMetrics = v),
                    ),

                    const SizedBox(height: 24),

                    if (isEdit) ...[
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                Navigator.pop(ctx);
                                _confirmRevoke(context, connNotifier);
                              },
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: AppColors.error),
                                foregroundColor: AppColors.error,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 13),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8)),
                              ),
                              child: const Text('Ngắt kết nối'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                connNotifier.updatePermissions(
                                  doctorId,
                                  doc_conn.ConnectionPermissions(
                                    shareProfile: shareProfile,
                                    shareMedications: shareMedications,
                                    shareAdherence: shareAdherence,
                                    shareMetrics: shareMetrics,
                                  ),
                                );
                                Navigator.pop(ctx);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content:
                                          Text('Đã cập nhật quyền chia sẻ')),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: AppColors.onPrimary,
                                elevation: 0,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 13),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8)),
                              ),
                              child: const Text('Lưu'),
                            ),
                          ),
                        ],
                      ),
                    ] else ...[
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () {
                            connNotifier.requestConnection(
                              doctorId,
                              doc_conn.ConnectionPermissions(
                                shareProfile: shareProfile,
                                shareMedications: shareMedications,
                                shareAdherence: shareAdherence,
                                shareMetrics: shareMetrics,
                              ),
                            );
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text(
                                      'Đã gửi yêu cầu kết nối tới bác sĩ')),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.onPrimary,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                          ),
                          child: const Text('Gửi yêu cầu kết nối'),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _consentTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: AppColors.textPrimary)),
                const SizedBox(height: 2),
                Text(subtitle,
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Switch(value: value, onChanged: onChanged, activeThumbColor: AppColors.primary),
        ],
      ),
    );
  }

  void _confirmRevoke(
      BuildContext context, doc_conn.DoctorConnectionNotifier connNotifier) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Ngắt kết nối với bác sĩ?'),
        content: Text(
            'Hành động này sẽ hủy liên kết hoàn toàn với bác sĩ $doctorName. Bác sĩ sẽ không thể xem dữ liệu và kênh chat sẽ đóng.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy',
                style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              connNotifier.revokeConnection(doctorId);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                    content: Text('Đã ngắt kết nối với bác sĩ $doctorName')),
              );
            },
            child: const Text('Ngắt kết nối',
                style: TextStyle(
                    color: AppColors.error, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
