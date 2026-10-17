import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/auth/auth_session.dart';

class ForumContentMenu extends StatelessWidget {
  const ForumContentMenu({
    super.key,
    required this.id,
    required this.authorId,
    required this.content,
    required this.onChanged,
    this.title,
  });
  final String id;
  final String authorId;
  final String content;
  final String? title;
  final VoidCallback onChanged;

  Future<void> _action(BuildContext context, String action) async {
    final base = title == null ? '/forum/comments/$id' : '/forum/posts/$id';
    if (action == 'delete') {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title == null ? 'Xóa bình luận?' : 'Xóa bài viết?'),
          content: const Text('Nội dung sẽ bị xóa khỏi diễn đàn.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Hủy'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Xóa'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
      try {
        await authSession.request('DELETE', base);
        onChanged();
        if (title != null && context.mounted) context.go('/forum');
      } catch (error) {
        if (context.mounted)
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
      return;
    }
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _ContentEditor(
        reporting: action == 'report',
        title: title,
        content: content,
        submit: (nextTitle, nextContent) async {
          if (action == 'report') {
            await authSession.request(
              'POST',
              '$base/report',
              body: {'reason': nextContent},
            );
          } else {
            await authSession.request(
              'PATCH',
              base,
              body: {
                if (title != null) 'title': nextTitle,
                'content': nextContent,
              },
            );
          }
        },
      ),
    );
    if (saved == true) {
      onChanged();
      if (action == 'report' && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đã gửi báo cáo để quản trị viên xem xét.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopupMenuButton<String>(
    tooltip: title == null ? 'Tùy chọn bình luận' : 'Tùy chọn bài viết',
    onSelected: (action) => _action(context, action),
    itemBuilder: (_) => [
      if (authorId == authSession.user?['id']) ...[
        const PopupMenuItem(value: 'edit', child: Text('Chỉnh sửa')),
        const PopupMenuItem(value: 'delete', child: Text('Xóa')),
      ],
      const PopupMenuItem(value: 'report', child: Text('Báo cáo vi phạm')),
    ],
  );
}

class _ContentEditor extends StatefulWidget {
  const _ContentEditor({
    required this.reporting,
    this.title,
    required this.content,
    required this.submit,
  });
  final bool reporting;
  final String? title;
  final String content;
  final Future<void> Function(String, String) submit;
  @override
  State<_ContentEditor> createState() => _ContentEditorState();
}

class _ContentEditorState extends State<_ContentEditor> {
  late final _title = TextEditingController(text: widget.title);
  late final _content = TextEditingController(
    text: widget.reporting ? '' : widget.content,
  );
  final _form = GlobalKey<FormState>();
  bool _busy = false;
  String? _error;
  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.submit(_title.text.trim(), _content.text.trim());
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted)
        setState(() {
          _busy = false;
          _error = error.toString();
        });
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_busy,
    child: AlertDialog(
      title: Text(widget.reporting ? 'Báo cáo vi phạm' : 'Chỉnh sửa nội dung'),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Form(
            key: _form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!widget.reporting && widget.title != null)
                  TextFormField(
                    controller: _title,
                    enabled: !_busy,
                    maxLength: 200,
                    decoration: const InputDecoration(labelText: 'Tiêu đề'),
                    validator: (value) => (value?.trim().length ?? 0) < 5
                        ? 'Nhập tiêu đề từ 5 ký tự.'
                        : null,
                  ),
                TextFormField(
                  controller: _content,
                  enabled: !_busy,
                  minLines: 3,
                  maxLines: 10,
                  maxLength: widget.reporting
                      ? 1000
                      : widget.title == null
                      ? 5000
                      : 10000,
                  decoration: InputDecoration(
                    labelText: widget.reporting ? 'Lý do báo cáo' : 'Nội dung',
                  ),
                  validator: (value) =>
                      (value?.trim().length ?? 0) < (widget.reporting ? 5 : 1)
                      ? 'Nhập nội dung hợp lệ.'
                      : null,
                ),
                if (_error != null)
                  Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        FilledButton(
          onPressed: _busy ? null : _save,
          child: Text(
            _busy
                ? 'Đang gửi…'
                : widget.reporting
                ? 'Gửi báo cáo'
                : 'Lưu thay đổi',
          ),
        ),
      ],
    ),
  );
}
