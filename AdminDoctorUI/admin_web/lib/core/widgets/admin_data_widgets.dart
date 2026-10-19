import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_colors.dart';

String adminDate(dynamic value) {
  final date = DateTime.tryParse(value?.toString() ?? '');
  return date == null
      ? 'Chưa có'
      : DateFormat('dd/MM/yyyy HH:mm').format(date.toLocal());
}

class AdminEmptyState extends StatelessWidget {
  final String title;
  final String message;
  const AdminEmptyState({
    super.key,
    required this.title,
    required this.message,
  });
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 16),
    child: Column(
      children: [
        const Icon(
          Icons.inbox_outlined,
          size: 36,
          color: AppColors.onSurfaceVariant,
        ),
        const SizedBox(height: 16),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.onSurfaceVariant),
        ),
      ],
    ),
  );
}

class AdminErrorPanel extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;
  const AdminErrorPanel({
    super.key,
    required this.error,
    required this.onRetry,
  });
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      children: [
        Text(
          error,
          style: const TextStyle(color: AppColors.error),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
          label: const Text('Thử lại'),
        ),
      ],
    ),
  );
}

class AdminStatusChip extends StatelessWidget {
  final String label;
  final bool positive;
  const AdminStatusChip({
    super.key,
    required this.label,
    this.positive = false,
  });
  @override
  Widget build(BuildContext context) => Chip(
    label: Text(label),
    backgroundColor: positive
        ? AppColors.badgeVerifiedBg
        : AppColors.badgePendingBg,
    labelStyle: TextStyle(
      color: positive
          ? AppColors.badgeVerifiedText
          : AppColors.badgePendingText,
    ),
    side: BorderSide.none,
  );
}

Future<String?> askAdminReason(
  BuildContext context, {
  required String title,
  required String description,
  required String action,
  bool requiredReason = true,
}) async {
  final controller = TextEditingController();
  final form = GlobalKey<FormState>();
  final result = await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: SizedBox(
        width: 480,
        child: Form(
          key: form,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(description),
                const SizedBox(height: 20),
                TextFormField(
                  controller: controller,
                  minLines: 2,
                  maxLines: 5,
                  maxLength: 1000,
                  decoration: InputDecoration(
                    labelText: requiredReason
                        ? 'Lý do xử lý'
                        : 'Ghi chú (không bắt buộc)',
                  ),
                  validator: (value) =>
                      requiredReason && (value?.trim().length ?? 0) < 5
                      ? 'Nhập lý do ít nhất 5 ký tự.'
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        ElevatedButton(
          onPressed: () {
            if (form.currentState!.validate()) {
              Navigator.pop(context, controller.text.trim());
            }
          },
          child: Text(action),
        ),
      ],
    ),
  );
  // Wait for the dialog's exit animation before releasing its controller.
  await Future<void>.delayed(const Duration(milliseconds: 250));
  controller.dispose();
  return result;
}
