import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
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
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Bác sĩ mới đăng ký',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.onSurface,
                ),
              ),
              TextButton(
                onPressed: onNavigateToDoctors,
                style: TextButton.styleFrom(enabledMouseCursor: SystemMouseCursors.click),
                child: const Text('Xem tất cả', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (doctors.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32.0),
                child: Text('Không có dữ liệu', style: TextStyle(color: AppColors.outline)),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: doctors.length,
              separatorBuilder: (context, index) => const Divider(height: 1, color: AppColors.surfaceContainer),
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

  const _DoctorListItem({
    required this.doctor,
    this.onNavigateToDoctors,
  });

  @override
  State<_DoctorListItem> createState() => _DoctorListItemState();
}

class _DoctorListItemState extends State<_DoctorListItem> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    final isPending = widget.doctor.status == 'pending';
    
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onNavigateToDoctors,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          decoration: BoxDecoration(
            color: _isHovering ? AppColors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundImage: NetworkImage(widget.doctor.avatarUrl),
                backgroundColor: AppColors.primaryContainer,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.doctor.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.onSurface,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.doctor.specialty,
                      style: const TextStyle(
                        color: AppColors.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: isPending ? AppColors.warning.withValues(alpha: 0.1) : AppColors.success.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      isPending ? 'Đang chờ' : 'Đã duyệt',
                      style: TextStyle(
                        color: isPending ? AppColors.warning : AppColors.success,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('dd/MM HH:mm').format(widget.doctor.submittedAt),
                    style: const TextStyle(
                      color: AppColors.outline,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
