import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/colors.dart';
import '../../domain/entities/forum_entities.dart';
import '../providers/forum_provider.dart';

class ForumCreateDialog extends ConsumerStatefulWidget {
  const ForumCreateDialog({super.key});
  @override
  ConsumerState<ForumCreateDialog> createState() => _ForumCreateDialogState();
}

class _ForumCreateDialogState extends ConsumerState<ForumCreateDialog> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _content = TextEditingController();
  late Future<List<Topic>> _topics;
  String? _topicId;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _topics = ref.read(forumRepoProvider).getTopics();
  }

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final post = await ref
          .read(forumRepoProvider)
          .createPost(_topicId!, _title.text, _content.text);
      if (mounted) Navigator.pop(context, post);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Chia sẻ chuyên môn'),
    scrollable: true,
    content: SizedBox(
      width: 520,
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FutureBuilder<List<Topic>>(
              future: _topics,
              builder: (context, snapshot) {
                if (snapshot.hasError)
                  return Column(
                    children: [
                      Text(
                        snapshot.error.toString(),
                        style: const TextStyle(color: AppColors.error),
                      ),
                      TextButton(
                        onPressed: () => setState(
                          () =>
                              _topics = ref.read(forumRepoProvider).getTopics(),
                        ),
                        child: const Text('Thử lại'),
                      ),
                    ],
                  );
                if (!snapshot.hasData) return const LinearProgressIndicator();
                if (snapshot.data!.isEmpty)
                  return const Text(
                    'Chưa có chuyên mục. Quản trị viên cần tạo chuyên mục trước khi đăng bài.',
                  );
                return DropdownButtonFormField<String>(
                  initialValue: _topicId,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Chuyên mục'),
                  items: snapshot.data!
                      .map(
                        (topic) => DropdownMenuItem(
                          value: topic.topicID,
                          child: Text(
                            topic.topicName,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: _saving
                      ? null
                      : (value) => setState(() => _topicId = value),
                  validator: (value) =>
                      value == null ? 'Hãy chọn chuyên mục' : null,
                );
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _title,
              maxLength: 200,
              enabled: !_saving,
              decoration: const InputDecoration(labelText: 'Tiêu đề'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Hãy nhập tiêu đề'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _content,
              minLines: 5,
              maxLines: 12,
              maxLength: 10000,
              enabled: !_saving,
              decoration: const InputDecoration(
                labelText: 'Nội dung chia sẻ',
                alignLabelWithHint: true,
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Hãy nhập nội dung'
                  : null,
            ),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: AppColors.error)),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: _saving ? null : () => Navigator.pop(context),
        child: const Text('Hủy'),
      ),
      FilledButton(
        onPressed: _saving || _topicId == null ? null : _save,
        child: Text(_saving ? 'Đang đăng...' : 'Đăng bài'),
      ),
    ],
  );
}
