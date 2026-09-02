import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/verification_request_model.dart';
import '../../application/verification_list_controller.dart';

class VerificationDetailDialog extends ConsumerStatefulWidget {
  final VerificationRequest request;
  final bool isReadOnly;

  const VerificationDetailDialog({
    super.key,
    required this.request,
    this.isReadOnly = false,
  });

  @override
  ConsumerState<VerificationDetailDialog> createState() =>
      _VerificationDetailDialogState();
}

class _VerificationDetailDialogState
    extends ConsumerState<VerificationDetailDialog> {
  bool _isRejecting = false;
  final _reasonController = TextEditingController();
  bool _isProcessing = false;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  void _onApprove() async {
    setState(() => _isProcessing = true);
    await ref
        .read(verificationListControllerProvider.notifier)
        .processRequest(widget.request.id, 'verified');
    if (mounted) Navigator.of(context).pop();
  }

  void _onReject() async {
    final reason = _reasonController.text.trim();
    if (reason.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập lý do từ chối!')),
      );
      return;
    }
    setState(() => _isProcessing = true);
    await ref
        .read(verificationListControllerProvider.notifier)
        .processRequest(widget.request.id, 'rejected', reason: reason);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: Colors.white,
      clipBehavior: Clip.antiAlias,
      child: Container(
        width: 640,
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Modal Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.badge_outlined,
                    color: AppColors.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Chi tiết hồ sơ xác minh Bác sĩ',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.onSurfaceVariant.withValues(
                            alpha: 0.7,
                          ),
                        ),
                      ),
                      Text(
                        widget.request.name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.close_rounded,
                    color: AppColors.outline,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Divider(height: 1),
            const SizedBox(height: 20),

            // Doctor Profile Summary Info Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.outlineVariant.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.primaryContainer.withValues(
                      alpha: 0.2,
                    ),
                    child: Text(
                      widget.request.name.isNotEmpty
                          ? widget.request.name[0].toUpperCase()
                          : 'D',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.request.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Email: ${widget.request.email}',
                          style: const TextStyle(
                            color: AppColors.onSurfaceVariant,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Certificate Document Preview Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text(
                  'Giấy chứng chỉ hành nghề (CCHN):',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: AppColors.onSurface,
                  ),
                ),
                Text(
                  'Tệp đính kèm',
                  style: TextStyle(fontSize: 12, color: AppColors.outline),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              height: 260,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLow,
                border: Border.all(
                  color: AppColors.outlineVariant.withValues(alpha: 0.5),
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  widget.request.certificateUrl,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(
                          Icons.description_outlined,
                          size: 48,
                          color: AppColors.outline,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Tệp bằng cấp chứng chỉ (Ảnh/PDF)',
                          style: TextStyle(
                            color: AppColors.outline,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Reject Reason Form (If triggered)
            if (_isRejecting) ...[
              TextField(
                controller: _reasonController,
                decoration: InputDecoration(
                  labelText: 'Lý do từ chối hồ sơ (*)',
                  hintText: 'Nhập chi tiết lý do hồ sơ chưa đạt tiêu chuẩn...',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: AppColors.error,
                      width: 1.5,
                    ),
                  ),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 20),
            ],

            // Action Buttons Bar
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (widget.isReadOnly)
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      enabledMouseCursor: SystemMouseCursors.click,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.check_rounded, size: 18),
                    label: const Text(
                      'Đóng',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  )
                else ...[
                  if (!_isRejecting)
                    OutlinedButton.icon(
                      onPressed: _isProcessing
                          ? null
                          : () => setState(() => _isRejecting = true),
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: AppColors.error,
                      ),
                      label: const Text(
                        'Từ chối hồ sơ',
                        style: TextStyle(
                          color: AppColors.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.errorContainer),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        enabledMouseCursor: SystemMouseCursors.click,
                      ),
                    )
                  else
                    TextButton(
                      onPressed: _isProcessing
                          ? null
                          : () => setState(() => _isRejecting = false),
                      style: TextButton.styleFrom(
                        enabledMouseCursor: SystemMouseCursors.click,
                      ),
                      child: const Text('Hủy thao tác từ chối'),
                    ),
                  const SizedBox(width: 12),
                  if (_isRejecting)
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.error,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        enabledMouseCursor: SystemMouseCursors.click,
                      ),
                      onPressed: _isProcessing ? null : _onReject,
                      icon: _isProcessing
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(Icons.check_rounded, size: 18),
                      label: const Text(
                        'Xác nhận Từ chối',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    )
                  else
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.success,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        enabledMouseCursor: SystemMouseCursors.click,
                      ),
                      onPressed: _isProcessing ? null : _onApprove,
                      icon: _isProcessing
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(Icons.verified_rounded, size: 18),
                      label: const Text(
                        'Duyệt hồ sơ Bác sĩ',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
