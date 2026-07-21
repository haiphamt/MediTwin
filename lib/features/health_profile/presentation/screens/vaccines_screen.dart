import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class VaccinesScreen extends StatelessWidget {
  const VaccinesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mockVaccines = [
      {'name': 'COVID-19 (Pfizer)', 'date': '20/12/2021', 'dose': 'MÅ©i 3 (TÄƒng cÆ°á»ng)'},
      {'name': 'CÃºm mÃ¹a (Vaxigrip)', 'date': '15/10/2025', 'dose': 'MÅ©i tiÃªm nháº¯c hÃ ng nÄƒm'},
      {'name': 'ViÃªm gan B', 'date': '01/05/2010', 'dose': 'HoÃ n thÃ nh'},
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Lá»‹ch tiÃªm chá»§ng'),
        backgroundColor: AppColors.background,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: () {},
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: mockVaccines.length,
        itemBuilder: (context, index) {
          final vax = mockVaccines[index];
          return Card(
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 12),
            color: theme.colorScheme.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: Colors.grey.withOpacity(0.2)),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.vaccines_rounded, color: Color(0xFF10B981)),
              ),
              title: Text(
                vax['name']!,
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(vax['dose']!, style: theme.textTheme.bodyMedium),
                    const SizedBox(height: 4),
                    Text(
                      'NgÃ y tiÃªm: ${vax['date']}',
                      style: theme.textTheme.labelSmall?.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
