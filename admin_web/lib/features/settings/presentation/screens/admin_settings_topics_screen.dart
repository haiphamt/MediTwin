import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/settings_provider.dart';

class AdminSettingsTopicsScreen extends ConsumerWidget {
  const AdminSettingsTopicsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(topicsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Quản lý chuyên mục Forum',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Quản lý cấu trúc diễn đàn sức khỏe',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: () => _showAddTopicDialog(context, ref),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Thêm chuyên mục mới', style: TextStyle(fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    elevation: 0,
                    enabledMouseCursor: SystemMouseCursors.click,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          // Content
          Expanded(
            child: state.isLoading && state.topics.isEmpty
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : state.topics.isEmpty
                    ? const Center(child: Text('Chưa có chuyên mục nào'))
                    : SingleChildScrollView(
                        padding: const EdgeInsets.all(24.0),
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.04),
                                blurRadius: 16,
                                offset: const Offset(0, 4),
                              ),
                            ],
                            border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.4)),
                          ),
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: double.infinity,
                                child: DataTable(
                                  headingRowColor: WidgetStateProperty.all(AppColors.surfaceContainerLow),
                                  dataRowMaxHeight: 68,
                                  columns: const [
                                    DataColumn(label: Text('STT', style: TextStyle(fontWeight: FontWeight.bold))),
                                    DataColumn(label: Text('Tên chuyên mục', style: TextStyle(fontWeight: FontWeight.bold))),
                                    DataColumn(label: Text('Số bài viết', style: TextStyle(fontWeight: FontWeight.bold))),
                                    DataColumn(label: Text('Ngày tạo', style: TextStyle(fontWeight: FontWeight.bold))),
                                    DataColumn(label: Text('Thao tác', style: TextStyle(fontWeight: FontWeight.bold))),
                                  ],
                                  rows: state.topics.asMap().entries.map((entry) {
                                    final index = entry.key;
                                    final topic = entry.value;
                                    return DataRow(
                                      cells: [
                                        DataCell(Text((index + 1).toString().padLeft(2, '0'), style: const TextStyle(fontWeight: FontWeight.bold))),
                                        DataCell(
                                          Row(
                                            children: [
                                              Container(
                                                width: 36,
                                                height: 36,
                                                decoration: BoxDecoration(
                                                  color: AppColors.primaryContainer.withValues(alpha: 0.2),
                                                  borderRadius: BorderRadius.circular(10),
                                                ),
                                                child: const Icon(Icons.category_rounded, size: 18, color: AppColors.primary),
                                              ),
                                              const SizedBox(width: 14),
                                              Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  Text(topic.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                                  if (topic.description.isNotEmpty)
                                                    Text(topic.description, style: const TextStyle(fontSize: 12, color: AppColors.outline)),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        DataCell(
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: AppColors.secondaryContainer.withValues(alpha: 0.2),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Text('${topic.postCount} bài', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.primary)),
                                          ),
                                        ),
                                        DataCell(Text(DateFormat('dd/MM/yyyy').format(topic.createdAt))),
                                        DataCell(
                                          Row(
                                            children: [
                                              IconButton(
                                                icon: const Icon(Icons.edit_outlined, color: AppColors.primary, size: 18),
                                                onPressed: () => _showEditTopicDialog(context, ref, topic.id, topic.name, topic.description),
                                                tooltip: 'Chỉnh sửa chuyên mục',
                                                mouseCursor: SystemMouseCursors.click,
                                                style: IconButton.styleFrom(backgroundColor: AppColors.primaryContainer.withValues(alpha: 0.15)),
                                              ),
                                              const SizedBox(width: 8),
                                              IconButton(
                                                icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error, size: 18),
                                                onPressed: () => _showDeleteDialog(context, ref, topic.id),
                                                tooltip: 'Xóa chuyên mục',
                                                mouseCursor: SystemMouseCursors.click,
                                                style: IconButton.styleFrom(backgroundColor: AppColors.errorContainer.withValues(alpha: 0.2)),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    );
                                  }).toList(),
                                ),
                              ),

                            ],
                          ),
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  void _showAddTopicDialog(BuildContext context, WidgetRef ref) {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Thêm chuyên mục'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Tên chuyên mục *', border: OutlineInputBorder()),
                validator: (v) => v!.trim().isEmpty ? 'Bắt buộc nhập' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: descCtrl,
                decoration: const InputDecoration(labelText: 'Mô tả', border: OutlineInputBorder()),
                maxLines: 3,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                final success = await ref.read(topicsProvider.notifier).addTopic(nameCtrl.text, descCtrl.text);
                if (success && ctx.mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Thêm thành công')));
                }
              }
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
  }

  void _showEditTopicDialog(BuildContext context, WidgetRef ref, String id, String initialName, String initialDesc) {
    final nameCtrl = TextEditingController(text: initialName);
    final descCtrl = TextEditingController(text: initialDesc);
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sửa chuyên mục'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Tên chuyên mục *', border: OutlineInputBorder()),
                validator: (v) => v!.trim().isEmpty ? 'Bắt buộc nhập' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: descCtrl,
                decoration: const InputDecoration(labelText: 'Mô tả', border: OutlineInputBorder()),
                maxLines: 3,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                final success = await ref.read(topicsProvider.notifier).updateTopic(id, nameCtrl.text, descCtrl.text);
                if (success && ctx.mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sửa thành công')));
                }
              }
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, WidgetRef ref, String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa chuyên mục'),
        content: const Text('Bạn có chắc chắn muốn xóa chuyên mục này không?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () async {
              final success = await ref.read(topicsProvider.notifier).deleteTopic(id);
              if (ctx.mounted) {
                Navigator.pop(ctx);
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Xóa thành công')));
                } else {
                  final error = ref.read(topicsProvider).error;
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error ?? 'Lỗi xóa')));
                }
              }
            },
            child: const Text('Xóa', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
