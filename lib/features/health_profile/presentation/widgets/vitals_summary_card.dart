import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/models/health_profile_model.dart';
import 'allergy_chip.dart';

class VitalsSummaryCard extends StatelessWidget {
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
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppColors.primary,
                ),
              ),
              if (unit.isNotEmpty) const SizedBox(width: 2),
              Text(
                unit,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
              Text(
                'Chá»‰ sá»‘ cÆ¡ thá»ƒ',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              GestureDetector(
                onTap: () {},
                child: const Icon(Icons.edit_rounded, color: AppColors.textSecondary, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildVitalItem(context, 'CÃ¢n náº·ng', profile.weight.toStringAsFixed(1), 'kg'),
              _buildVitalItem(context, 'Chiá»u cao', profile.height.toStringAsFixed(0), 'cm'),
              _buildVitalItem(context, 'NhÃ³m mÃ¡u', profile.bloodType, ''),
              _buildVitalItem(context, 'BMI', profile.bmi.toStringAsFixed(1), ''),
            ],
          ),
          if (profile.allergies.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Divider(color: AppColors.border, height: 1),
            ),
            Text(
              'Dá»‹ á»©ng / Chá»‘ng chá»‰ Ä‘á»‹nh',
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
}
