import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../l10n/app_localizations.dart';

class AddNewBottomSheet extends StatelessWidget {
  const AddNewBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n?.add ?? 'Thêm mới',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildOption(
                context,
                icon: Icons.medication_rounded,
                title: 'Thêm thuốc vào tủ',
                subtitle: 'Thêm thuốc không kê đơn hoặc thuốc lẻ mới',
                color: const Color(0xFF2563EB),
                onTap: () {
                  Navigator.pop(context);
                  context.push('/add-medicine');
                },
              ),
              _buildOption(
                context,
                icon: Icons.document_scanner_rounded,
                title: 'Quét & Thêm đơn thuốc',
                subtitle: 'Chụp hoặc nhập đơn thuốc chỉ định từ bác sĩ',
                color: const Color(0xFF0D9488),
                onTap: () {
                  Navigator.pop(context);
                  context.push('/add-prescription');
                },
              ),
              _buildOption(
                context,
                icon: Icons.alarm_add_rounded,
                title: l10n?.createScheduleAction ?? 'Tạo lịch uống thuốc',
                subtitle: 'Thiết lập cữ uống định kỳ và thông báo nhắc nhở',
                color: const Color(0xFFD97706),
                onTap: () {
                  Navigator.pop(context);
                  context.push('/create-schedule');
                },
              ),
              _buildOption(
                context,
                icon: Icons.biotech_rounded,
                title: l10n?.addLabResultTitle ?? 'Thêm kết quả xét nghiệm',
                subtitle: l10n?.labResultsTitle ?? 'Lưu trữ hồ sơ xét nghiệm chỉ số máu, nước tiểu...',
                color: const Color(0xFF7C3AED),
                onTap: () {
                  Navigator.pop(context);
                  context.push('/add-lab-result');
                },
              ),
              _buildOption(
                context,
                icon: Icons.vaccines_rounded,
                title: l10n?.addVaccineTitle ?? 'Thêm lịch tiêm chủng',
                subtitle: l10n?.vaccinesTitle ?? 'Theo dõi lịch hẹn và nhắc mũi tiêm kế tiếp',
                color: const Color(0xFFE11D48),
                onTap: () {
                  Navigator.pop(context);
                  context.push('/add-vaccine');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? color,
  }) {
    final theme = Theme.of(context);
    final itemColor = color ?? theme.colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: itemColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: itemColor, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.chevron_right_rounded,
                  color: Colors.grey[400],
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
