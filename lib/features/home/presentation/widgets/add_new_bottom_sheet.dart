import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mediadmin/core/theme/app_colors.dart';
class AddNewBottomSheet extends StatelessWidget {
  const AddNewBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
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
                'ThÃªm má»›i',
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
            icon: Icons.medication_rounded,
            title: 'ThÃªm thuá»‘c',
            subtitle: 'ThÃªm vÃ o tá»§ thuá»‘c cÃ¡ nhÃ¢n hoáº·c gia Ä‘Ã¬nh',
            onTap: () {
              Navigator.pop(context);
              context.push('/add-medicine');
            },
          ),
          _buildOption(
            context,
            icon: Icons.receipt_long_rounded,
            title: 'ThÃªm Ä‘Æ¡n thuá»‘c',
            subtitle: 'QuÃ©t Ä‘Æ¡n thuá»‘c báº±ng hÃ¬nh áº£nh',
            onTap: () {
              Navigator.pop(context);
              context.push('/add-prescription');
            },
          ),
          _buildOption(
            context,
            icon: Icons.biotech_rounded,
            title: 'ThÃªm káº¿t quáº£ xÃ©t nghiá»‡m',
            subtitle: 'LÆ°u trá»¯ káº¿t quáº£ khÃ¡m bá»‡nh',
            onTap: () {
              Navigator.pop(context);
              // TODO: Navigate to Add Lab Result
            },
          ),
          _buildOption(
            context,
            icon: Icons.vaccines_rounded,
            title: 'ThÃªm lá»‹ch tiÃªm',
            subtitle: 'Theo dÃµi vÃ  nháº¯c lá»‹ch tiÃªm chá»§ng',
            onTap: () {
              Navigator.pop(context);
              // TODO: Navigate to Add Vaccine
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
