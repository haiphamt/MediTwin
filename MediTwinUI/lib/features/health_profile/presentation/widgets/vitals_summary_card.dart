import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/models/health_profile_model.dart';
import '../providers/health_profile_provider.dart';
import 'allergy_chip.dart';

class VitalsSummaryCard extends ConsumerWidget {
  final HealthProfileModel profile;

  const VitalsSummaryCard({super.key, required this.profile});

  Widget _buildVitalItem(BuildContext context, String label, String value, String unit) {
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.primary,
                  ),
                ),
                if (unit.isNotEmpty) ...[
                  const TextSpan(text: ' '),
                  TextSpan(
                    text: unit,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withAlpha(5),
            blurRadius: 32,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Chỉ số cơ thể',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),

              GestureDetector(
                onTap: () => _showEditVitalsDialog(context, ref),
                child: const Icon(Icons.edit_rounded, color: AppColors.textSecondary, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildVitalItem(context, 'Cân nặng', profile.weight.toStringAsFixed(1), 'kg'),
              _buildVitalItem(context, 'Chiều cao', profile.height.toStringAsFixed(0), 'cm'),
              _buildVitalItem(context, 'Nhóm máu', profile.bloodType, ''),
              _buildVitalItem(context, 'BMI', profile.bmi.toStringAsFixed(1), ''),
            ],
          ),
          if (profile.allergies.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Divider(color: AppColors.border, height: 1),
            ),
            Text(
              'Dị ứng / Chống chỉ định',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: AppColors.error,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: profile.allergies.map((a) => AllergyChip(label: a)).toList(),
            ),
          ]
        ],
      ),
    );
  }

  void _showEditVitalsDialog(BuildContext context, WidgetRef ref) {
    final heightController = TextEditingController(text: profile.height.toStringAsFixed(0));
    final weightController = TextEditingController(text: profile.weight.toStringAsFixed(1));
    final bloodTypeController = TextEditingController(text: profile.bloodType);
    final allergyController = TextEditingController(text: profile.allergies.join(', '));

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).colorScheme.surface,
          title: const Text('Cập nhật chỉ số cơ thể'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: heightController,
                  decoration: const InputDecoration(labelText: 'Chiều cao (cm)'),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: weightController,
                  decoration: const InputDecoration(labelText: 'Cân nặng (kg)'),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                ),
                TextField(
                  controller: bloodTypeController,
                  decoration: const InputDecoration(labelText: 'Nhóm máu'),
                ),
                TextField(
                  controller: allergyController,
                  decoration: const InputDecoration(
                    labelText: 'Dị ứng / Chống chỉ định (cách nhau bởi dấu phẩy)',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy'),
            ),
            TextButton(
              onPressed: () {
                final height = double.tryParse(heightController.text) ?? profile.height;
                final weight = double.tryParse(weightController.text) ?? profile.weight;
                final bloodType = bloodTypeController.text.trim();
                final allergyStr = allergyController.text.trim();
                final allergies = allergyStr.isEmpty
                    ? <String>[]
                    : allergyStr.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();

                final updated = profile.copyWith(
                  height: height,
                  weight: weight,
                  bloodType: bloodType,
                  allergies: allergies,
                  lastUpdated: DateTime.now(),
                );

                ref.read(healthProfileProvider.notifier).updateProfile(updated);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Đã cập nhật chỉ số cơ thể!'), backgroundColor: Colors.green),
                );
              },
              child: const Text('Lưu'),
            ),
          ],
        );
      },
    );
  }
}
