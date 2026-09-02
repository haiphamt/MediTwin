import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../data/admin_dashboard_repository.dart';
import 'package:intl/intl.dart';

class RecentDoctorList extends StatelessWidget {
  final List<NewDoctorRegistration> doctors;
  final VoidCallback? onNavigateToDoctors;

  const RecentDoctorList({
    super.key,
    required this.doctors,
    this.onNavigateToDoctors,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xxl),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with Soft Pastel "View All" pill button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hồ sơ & Yêu cầu gần đây',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.onSurface,
                      letterSpacing: -0.2,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Bác sĩ mới đăng ký đang chờ xét duyệt',
                    style: TextStyle(fontSize: 12, color: AppColors.outline),
                  ),
                ],
              ),
              InkWell(
                onTap: onNavigateToDoctors,
                borderRadius: BorderRadius.circular(20),
                mouseCursor: SystemMouseCursors.click,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.pastelBlueBg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.pastelBlueBorder.withValues(alpha: 0.8),
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Xem tất cả',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 14,
                        color: AppColors.primary,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (doctors.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32.0),
                child: Text(
                  'Không có hồ sơ nào đang chờ duyệt',
                  style: TextStyle(color: AppColors.outline),
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: doctors.length > 4 ? 4 : doctors.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final doc = doctors[index];
                return _DoctorListItem(
                  doctor: doc,
                  onNavigateToDoctors: onNavigateToDoctors,
                );
              },
            ),
        ],
      ),
    );
  }
}

class _DoctorListItem extends StatefulWidget {
  final NewDoctorRegistration doctor;
  final VoidCallback? onNavigateToDoctors;

  const _DoctorListItem({required this.doctor, this.onNavigateToDoctors});

  @override
  State<_DoctorListItem> createState() => _DoctorListItemState();
}

class _DoctorListItemState extends State<_DoctorListItem> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    final isPending = widget.doctor.status == 'pending';
    final dateFormatted = DateFormat(
      'dd/MM/yyyy',
    ).format(widget.doctor.submittedAt);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onNavigateToDoctors,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _isHovering
                ? AppColors.pastelBlueBg.withValues(alpha: 0.5)
                : AppColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: _isHovering
                  ? AppColors.pastelBlueBorder
                  : AppColors.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundImage: NetworkImage(widget.doctor.avatarUrl),
                backgroundColor: AppColors.pastelBlueBg,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.doctor.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.onSurface,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            widget.doctor.specialty,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '•  $dateFormatted',
                          style: const TextStyle(
                            color: AppColors.outline,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: isPending
                      ? AppColors.pastelAmberBg
                      : AppColors.pastelGreenBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isPending
                        ? AppColors.pastelAmberBorder
                        : AppColors.pastelGreenBorder,
                  ),
                ),
                child: Text(
                  isPending ? 'Chờ duyệt' : 'Đã duyệt',
                  style: TextStyle(
                    color: isPending
                        ? AppColors.pastelAmberText
                        : AppColors.pastelGreenText,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: AppColors.outline,
                size: 14,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
