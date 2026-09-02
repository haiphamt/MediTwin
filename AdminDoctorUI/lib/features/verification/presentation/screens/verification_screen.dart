import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/colors.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../providers/verification_provider.dart';
import '../widgets/verification_status_card.dart';
import '../widgets/certificate_upload_widget.dart';

class VerificationScreen extends ConsumerWidget {
  const VerificationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(verificationProvider);
    final canGoBack = Navigator.of(context).canPop();

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: const Text(
          'Xác minh tài khoản Bác sĩ',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: Colors.white,
          ),
        ),
        backgroundColor: AppColors.primary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: canGoBack
            ? const Padding(
                padding: EdgeInsets.only(left: 12),
                child: Center(
                  child: AppBackButton(variant: AppBackButtonVariant.light),
                ),
              )
            : null,
        automaticallyImplyLeading: canGoBack,
      ),
      body: state.isLoading
          ? const LoadingWidget(message: 'Đang kiểm tra trạng thái xác minh...')
          : RefreshIndicator(
              onRefresh: () async {
                await ref.read(verificationProvider.notifier).checkStatus();
              },
              color: AppColors.primary,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    VerificationStatusCard(
                      status: state.verification?.status ?? 'none',
                      reason: state.verification?.reason,
                    ),
                    const SizedBox(height: 20),
                    if (state.verification?.status != 'approved') ...[
                      const CertificateUploadWidget(),
                      const SizedBox(height: 20),
                    ],
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: OutlinedButton.icon(
                        onPressed: () => ref
                            .read(verificationProvider.notifier)
                            .checkStatus(),
                        icon: const Icon(Icons.refresh_rounded, size: 20),
                        label: const Text(
                          'Cập nhật trạng thái mới nhất',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(
                            color: AppColors.primary,
                            width: 1.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
