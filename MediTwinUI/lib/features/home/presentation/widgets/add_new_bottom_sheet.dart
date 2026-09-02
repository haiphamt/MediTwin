import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../l10n/app_localizations.dart';

class AddNewBottomSheet extends StatelessWidget {
  const AddNewBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n?.add ?? 'Thêm mới',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildOption(
            context,
            icon: Icons.biotech_rounded,
            title: l10n?.addLabResultTitle ?? 'Thêm kết quả xét nghiệm',
            subtitle: l10n?.labResultsTitle ?? 'Lưu trữ kết quả khám bệnh',
            onTap: () {
              Navigator.pop(context);
              context.push('/add-lab-result');
            },
          ),
          _buildOption(
            context,
            icon: Icons.vaccines_rounded,
            title: l10n?.addVaccineTitle ?? 'Thêm lịch tiêm',
            subtitle: l10n?.vaccinesTitle ?? 'Theo dõi và nhắc lịch tiêm chủng',
            onTap: () {
              Navigator.pop(context);
              context.push('/add-vaccine');
            },
          ),
        ],
      ),
    );
  }

  Widget _buildOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: theme.colorScheme.primary.withAlpha(25),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: theme.colorScheme.primary),
      ),
      title: Text(title, style: theme.textTheme.titleMedium),
      subtitle: Text(subtitle, style: theme.textTheme.bodyMedium),
      onTap: onTap,
    );
  }
}
