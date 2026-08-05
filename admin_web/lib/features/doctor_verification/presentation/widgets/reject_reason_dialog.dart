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
    
    ref.read(doctorListProvider.notifier).rejectDoctor(widget.verificationId, reason).then((success) {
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
      title: Text('Từ chối hồ sơ - ${widget.doctorName}'),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Vui lòng nhập lý do từ chối để bác sĩ có thể bổ sung hồ sơ:'),
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Nhập lý do chi tiết...',
                errorText: _isError ? 'Lý do từ chối không được để trống' : null,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: AppColors.error),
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
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Hủy', style: TextStyle(color: AppColors.outline)),
        ),
        ElevatedButton(
          onPressed: _submit,
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
          child: const Text('Từ chối', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}
