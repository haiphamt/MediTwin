import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../providers/health_profile_provider.dart';
import '../widgets/health_module_card.dart';
import '../widgets/vitals_summary_card.dart';

class HealthScreen extends ConsumerWidget {
  const HealthScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(healthProfileProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Trung tÃ¢m Sá»©c khá»e'),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {},
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // ignore: unused_result
          ref.refresh(healthProfileProvider);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Health Profile Summary (Vitals & Allergies)
              profileAsync.when(
                data: (profile) => VitalsSummaryCard(profile: profile),
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32.0),
                    child: CircularProgressIndicator(),
                  ),
                ),
                error: (err, stack) => Center(
                  child: Text(
                    'Lá»—i táº£i há»“ sÆ¡',
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ),
              ),
              
              const SizedBox(height: 32),
              
              Text(
                'Quáº£n lÃ½ y táº¿',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              
              // 2. Health Modules (List)
              HealthModuleCard(
                title: 'Tá»§ thuá»‘c & ÄÆ¡n thuá»‘c',
                subtitle: 'Quáº£n lÃ½ thuá»‘c Ä‘ang dÃ¹ng',
                icon: Icons.medication_rounded,
                color: AppColors.primary,
                onTap: () {
                  context.push('/medicine-list');
                },
              ),
              const SizedBox(height: 16),
              HealthModuleCard(
                title: 'Káº¿t quáº£ xÃ©t nghiá»‡m',
                subtitle: 'Theo dÃµi sinh hÃ³a, huyáº¿t há»c',
                icon: Icons.science_rounded,
                color: const Color(0xFF8B5CF6), // Purple
                onTap: () {
                  context.push('/lab-results');
                },
              ),
              const SizedBox(height: 16),
              HealthModuleCard(
                title: 'Lá»‹ch tiÃªm chá»§ng',
                subtitle: 'Sá»• tiÃªm vaccine',
                icon: Icons.vaccines_rounded,
                color: const Color(0xFF10B981), // Emerald Green
                onTap: () {
                  context.push('/vaccines');
                },
              ),
              
              const SizedBox(height: 120), // Extra space for Floating Dock
            ],
          ),
        ),
      ),
    );
  }
}
