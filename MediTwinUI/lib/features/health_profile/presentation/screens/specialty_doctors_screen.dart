import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/shared_widgets/offline_banner_wrapper.dart';
import '../../../community/presentation/providers/doctor_connection_provider.dart'
    as doc_conn;

class SpecialtyDoctorsScreen extends ConsumerWidget {
  final String specialtyName;

  const SpecialtyDoctorsScreen({super.key, required this.specialtyName});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final connState = ref.watch(doc_conn.doctorConnectionProvider);
    final connNotifier = ref.read(doc_conn.doctorConnectionProvider.notifier);

    // Filter doctors by specialty with loose matching
    final filtered = connState.doctors.where((doc) {
      final spec = doc.specialty.toLowerCase();
      final target = specialtyName.toLowerCase();
      if (target.contains('nội khoa') || target.contains('nội tổng quát')) {
        return spec.contains('nội tổng quát') || spec.contains('nội khoa');
      }
      if (target.contains('tim mạch')) {
        return spec.contains('tim mạch');
      }
      if (target.contains('nhi khoa') || target.contains('nhi')) {
        return spec.contains('nhi');
      }
      if (target.contains('da liễu')) {
        return spec.contains('da liễu');
      }
      if (target.contains('răng hàm mặt') || target.contains('nha khoa')) {
        return spec.contains('răng') ||
            spec.contains('nha') ||
            spec.contains('hàm');
      }
      if (target.contains('nhãn khoa') || target.contains('mắt')) {
        return spec.contains('nhãn') || spec.contains('mắt');
      }
      return spec.contains(target);
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          specialtyName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.textPrimary,
          ),
          onPressed: () => context.pop(),
        ),
        titleTextStyle: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
      body: OfflineBannerWrapper(
        child: SafeArea(
          child: filtered.isEmpty
              ? _buildEmptyState(context)
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final doc = filtered[index];
                    final conn = connNotifier.getConnection(doc.id);
                    return _buildDoctorCard(context, ref, doc, conn.state);
                  },
                ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.person_search_rounded,
              size: 64,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 16),
            Text(
              'Chưa có bác sĩ hoạt động',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Chưa có bác sĩ chuyên khoa $specialtyName hoạt động trên hệ thống trong khu vực này.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: 150,
              height: 40,
              child: ElevatedButton(
                onPressed: () => context.pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.onPrimary,
                  elevation: 0,
                ),
                child: const Text(
                  'Quay lại',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDoctorCard(
    BuildContext context,
    WidgetRef ref,
    doc_conn.DoctorModel doc,
    doc_conn.DoctorConnectionStatus connState,
  ) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: () {
        context.push(
          '/doctor-profile',
          extra: {'id': doc.id, 'name': doc.name, 'specialty': doc.specialty},
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar
            CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.accent,
              child: Text(
                doc.avatar,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                  fontSize: 18,
                ),
              ),
            ),
            const SizedBox(width: 16),

            // Info Section
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          doc.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (doc.isVerified) ...[
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.verified_rounded,
                          color: AppColors.primary,
                          size: 16,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    doc.specialty,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (doc.hospital.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      doc.hospital,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),

                  // Connection status badge and Action button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildStatusBadge(connState),
                      const SizedBox(width: 8),
                      _buildActionCTA(context, doc, connState),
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

  Widget _buildStatusBadge(doc_conn.DoctorConnectionStatus connState) {
    String text;
    Color bgColor;
    Color textColor;

    switch (connState) {
      case doc_conn.DoctorConnectionStatus.active:
        text = 'Đang kết nối';
        bgColor = AppColors.success.withAlpha(20);
        textColor = AppColors.success;
        break;
      case doc_conn.DoctorConnectionStatus.requested:
        text = 'Chờ xác nhận';
        bgColor = AppColors.warning.withAlpha(20);
        textColor = AppColors.warning;
        break;
      case doc_conn.DoctorConnectionStatus.rejected:
        text = 'Từ chối';
        bgColor = AppColors.error.withAlpha(20);
        textColor = AppColors.error;
        break;
      case doc_conn.DoctorConnectionStatus.revoked:
        text = 'Đã ngắt';
        bgColor = AppColors.border.withAlpha(120);
        textColor = AppColors.textSecondary;
        break;
      case doc_conn.DoctorConnectionStatus.blocked:
        text = 'Đã chặn';
        bgColor = AppColors.error.withAlpha(20);
        textColor = AppColors.error;
        break;
      case doc_conn.DoctorConnectionStatus.none:
        text = 'Chưa kết nối';
        bgColor = AppColors.primary.withAlpha(15);
        textColor = AppColors.primary;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildActionCTA(
    BuildContext context,
    doc_conn.DoctorModel doc,
    doc_conn.DoctorConnectionStatus connState,
  ) {
    if (connState == doc_conn.DoctorConnectionStatus.active) {
      return SizedBox(
        height: 32,
        child: ElevatedButton.icon(
          onPressed: () {
            context.push(
              '/chat',
              extra: {'doctorId': doc.id, 'title': doc.name, 'isGroup': false},
            );
          },
          icon: const Icon(Icons.chat_rounded, size: 14),
          label: const Text(
            'Nhắn tin',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.onPrimary,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 12),
          ),
        ),
      );
    }

    return SizedBox(
      height: 32,
      child: OutlinedButton(
        onPressed: connState == doc_conn.DoctorConnectionStatus.blocked
            ? null
            : () {
                context.push(
                  '/doctor-profile',
                  extra: {
                    'id': doc.id,
                    'name': doc.name,
                    'specialty': doc.specialty,
                  },
                );
              },
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: AppColors.border),
          foregroundColor: AppColors.textPrimary,
          padding: const EdgeInsets.symmetric(horizontal: 12),
        ),
        child: const Text(
          'Xem hồ sơ',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
