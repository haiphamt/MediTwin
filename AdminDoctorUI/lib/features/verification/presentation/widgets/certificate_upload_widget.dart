import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../providers/verification_provider.dart';

class CertificateUploadWidget extends ConsumerStatefulWidget {
  const CertificateUploadWidget({super.key});

  @override
  ConsumerState<CertificateUploadWidget> createState() =>
      _CertificateUploadWidgetState();
}

class _CertificateUploadWidgetState
    extends ConsumerState<CertificateUploadWidget> {
  final _formKey = GlobalKey<FormState>();
  final _licenseController = TextEditingController();
  final _specialtyController = TextEditingController();
  final _workplaceController = TextEditingController();

  String? _selectedFile;
  double _uploadProgress = 0.0;
  bool _isUploading = false;

  void _pickFile() {
    setState(() {
      _isUploading = true;
      _uploadProgress = 0.3;
    });

    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _uploadProgress = 0.7);
    });

    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) {
        setState(() {
          _uploadProgress = 1.0;
          _isUploading = false;
          _selectedFile = 'chung_chi_hanh_nghe_bs.pdf';
        });
      }
    });
  }

  @override
  void dispose() {
    _licenseController.dispose();
    _specialtyController.dispose();
    _workplaceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(verificationProvider);

    return AppCard(
      padding: const EdgeInsets.all(22),
      borderRadius: 24,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.verified_outlined,
                    color: AppColors.primary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Cập nhật hồ sơ xác minh',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            if (state.error != null)
              Container(
                padding: const EdgeInsets.all(14),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.error.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: AppColors.error,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        state.error!,
                        style: const TextStyle(
                          color: AppColors.error,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // License Number
            TextFormField(
              controller: _licenseController,
              validator: (value) => value == null || value.isEmpty
                  ? 'Vui lòng nhập chứng chỉ hành nghề'
                  : null,
              decoration: _buildDecoration(
                'Số CCHN / Giấy phép hành nghề',
                Icons.badge_outlined,
              ),
            ),
            const SizedBox(height: 14),

            // Specialty
            TextFormField(
              controller: _specialtyController,
              validator: (value) => value == null || value.isEmpty
                  ? 'Vui lòng nhập chuyên khoa'
                  : null,
              decoration: _buildDecoration(
                'Chuyên khoa (VD: Nội khoa, Nhi khoa)',
                Icons.medical_services_outlined,
              ),
            ),
            const SizedBox(height: 14),

            // Workplace
            TextFormField(
              controller: _workplaceController,
              validator: (value) => value == null || value.isEmpty
                  ? 'Vui lòng nhập nơi công tác'
                  : null,
              decoration: _buildDecoration(
                'Nơi công tác (Bệnh viện / Phòng khám)',
                Icons.local_hospital_outlined,
              ),
            ),
            const SizedBox(height: 20),

            // File Upload & Preview Area
            const Text(
              'Tài liệu xác minh (CCCD / Giấy phép)',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),

            GestureDetector(
              onTap: _isUploading ? null : _pickFile,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _selectedFile != null
                      ? AppColors.primary.withValues(alpha: 0.04)
                      : AppColors.scaffoldBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _selectedFile != null
                        ? AppColors.primary.withValues(alpha: 0.5)
                        : AppColors.border,
                    width: 1.5,
                  ),
                ),
                child: Column(
                  children: [
                    if (_isUploading) ...[
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: _uploadProgress,
                          backgroundColor: AppColors.border,
                          color: AppColors.primary,
                          minHeight: 6,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Đang tải lên... ${(_uploadProgress * 100).toInt()}%',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ] else if (_selectedFile != null) ...[
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.verifiedGreen.withValues(
                                alpha: 0.1,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.picture_as_pdf_rounded,
                              color: AppColors.verifiedGreen,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _selectedFile!,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13.5,
                                    color: AppColors.textPrimary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                const Text(
                                  'Đã sẵn sàng gửi duyệt (PDF / Image)',
                                  style: TextStyle(
                                    color: AppColors.verifiedGreen,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.refresh_rounded,
                              color: AppColors.textSecondary,
                              size: 20,
                            ),
                            onPressed: _pickFile,
                          ),
                        ],
                      ),
                    ] else ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.08),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.cloud_upload_outlined,
                          size: 32,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Nhấn để tải lên bản chụp CCCD & CCHN',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13.5,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Hỗ trợ định dạng PDF, JPG, PNG (tối đa 10MB)',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: state.isLoading
                    ? null
                    : () {
                        if (_formKey.currentState!.validate()) {
                          if (_selectedFile == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text(
                                  'Vui lòng tải lên tài liệu xác minh',
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                            return;
                          }
                          ref
                              .read(verificationProvider.notifier)
                              .submit(
                                _licenseController.text,
                                _specialtyController.text,
                                _workplaceController.text,
                                'https://storage.meditwin.com/docs/$_selectedFile',
                              );
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26),
                  ),
                  elevation: 2,
                ),
                child: state.isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'GỬI HỒ SƠ XÉT DUYỆT',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          letterSpacing: 0.5,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _buildDecoration(String hint, IconData icon) {
    return InputDecoration(
      prefixIcon: Icon(icon, color: AppColors.textSecondary, size: 20),
      hintText: hint,
      hintStyle: const TextStyle(color: AppColors.textHint, fontSize: 13.5),
      filled: true,
      fillColor: AppColors.scaffoldBg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }
}
