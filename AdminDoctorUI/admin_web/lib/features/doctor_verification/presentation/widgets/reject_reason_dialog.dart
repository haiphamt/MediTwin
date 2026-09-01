import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/doctor_list_provider.dart';

class RejectReasonDialog extends ConsumerStatefulWidget {
  final String verificationId;
  final String doctorName;

  const RejectReasonDialog({
    super.key,
    required this.verificationId,
    required this.doctorName,
  });

  @override
  ConsumerState<RejectReasonDialog> createState() => _RejectReasonDialogState();
}

class _RejectReasonDialogState extends ConsumerState<RejectReasonDialog> {
  final _controller = TextEditingController();
  bool _isError = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final reason = _controller.text.trim();
    if (reason.isEmpty) {
      setState(() => _isError = true);
      return;
    }

    ref
        .read(doctorListProvider.notifier)
        .rejectDoctor(widget.verificationId, reason)
        .then((success) {
          if (success && mounted) {
            Navigator.of(context).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Đã từ chối hồ sơ thành công')),
            );
          }
        });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: Colors.white,
      titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      actionsPadding: const EdgeInsets.all(24),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.pastelRoseBg,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.pastelRoseBorder),
            ),
            child: const Icon(
              Icons.warning_amber_rounded,
              color: AppColors.pastelRoseText,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              'Từ chối hồ sơ',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: AppColors.onSurface,
              ),
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bác sĩ: ${widget.doctorName}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: AppColors.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Vui lòng nhập lý do từ chối để bác sĩ có thể bổ sung hồ sơ:',
              style: TextStyle(
                color: AppColors.onSurfaceVariant,
                fontSize: 13,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              maxLines: 4,
              decoration: InputDecoration(
                hintText:
                    'Nhập lý do chi tiết (ví dụ: Thiếu chứng chỉ hành nghề, ảnh mờ...)...',
                errorText: _isError
                    ? 'Lý do từ chối không được để trống'
                    : null,
                filled: true,
                fillColor: AppColors.surfaceContainerLow,
                prefixIcon: const Icon(
                  Icons.comment_outlined,
                  size: 20,
                  color: AppColors.outline,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: AppColors.outlineVariant.withValues(alpha: 0.6),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: AppColors.error,
                    width: 1.5,
                  ),
                ),
              ),
              onChanged: (val) {
                if (_isError && val.trim().isNotEmpty) {
                  setState(() => _isError = false);
                }
              },
            ),
          ],
        ),
      ),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(),
          style: OutlinedButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          ),
          child: const Text('Hủy'),
        ),
        ElevatedButton(
          onPressed: _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.pastelRoseBg,
            foregroundColor: AppColors.pastelRoseText,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            elevation: 0,
            side: const BorderSide(color: AppColors.pastelRoseBorder),
          ),
          child: const Text(
            'Từ chối',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
