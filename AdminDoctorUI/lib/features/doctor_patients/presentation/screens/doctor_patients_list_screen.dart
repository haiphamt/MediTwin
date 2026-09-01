import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/colors.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../../core/widgets/app_fade_slide.dart';
import '../providers/doctor_patients_provider.dart';
import '../widgets/doctor_patient_card.dart';

class DoctorPatientsListScreen extends ConsumerWidget {
  const DoctorPatientsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final patientsAsync = ref.watch(doctorPatientsProvider);
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: const Text(
          'Bệnh nhân của tôi',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        elevation: 0.5,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: patientsAsync.when(
        loading: () => const LoadingWidget(),
        error: (e, _) => Center(
          child: Text(
            'Lỗi: $e',
            style: const TextStyle(color: AppColors.error),
          ),
        ),
        data: (patients) => ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: patients.length,
          itemBuilder: (ctx, i) => AppFadeSlide(
            index: i,
            delayMs: 40,
            duration: const Duration(milliseconds: 260),
            child: DoctorPatientCard(patient: patients[i]),
          ),
        ),
      ),
    );
  }
}
