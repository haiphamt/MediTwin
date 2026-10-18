import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/admin_api.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/admin_data_widgets.dart';

class AdminSettingsTopicsScreen extends ConsumerStatefulWidget {
  const AdminSettingsTopicsScreen({super.key});
  @override
  ConsumerState<AdminSettingsTopicsScreen> createState() =>
      _AdminSettingsTopicsScreenState();
}

class _AdminSettingsTopicsScreenState
    extends ConsumerState<AdminSettingsTopicsScreen> {
  List<Map<String, dynamic>> _topics = [];
  bool _loading = true;
  bool _busy = false;
  String? _error;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await ref.read(adminApiProvider).get('/admin/forum/topics');
      if (mounted) {
        setState(
          () => _topics = (data as List)
              .map((e) => Map<String, dynamic>.from(e as Map))
              .toList(),
        );
      }
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _edit([Map<String, dynamic>? topic]) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) =>
          _TopicDialog(api: ref.read(adminApiProvider), topic: topic),
    );
    if (saved == true && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Đã lưu chuyên mục.')));
      await _load();
    }
  }

  Future<void> _toggleActive(Map<String, dynamic> topic) async {
    final active = topic['is_active'] != false;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(active ? 'Lưu trữ chuyên mục?' : 'Mở lại chuyên mục?'),
        content: Text(
          active
              ? 'Thành viên không thể đăng bài mới vào “${topic['name']}”. Bài viết và lịch sử vẫn được giữ lại.'
              : 'Thành viên có thể tiếp tục đăng bài vào “${topic['name']}”.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(active ? 'Lưu trữ' : 'Mở lại'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    try {
      final api = ref.read(adminApiProvider);
      if (active) {
        await api.delete('/admin/forum/topics/${topic['id']}');
      } else {
        await api.patch('/admin/forum/topics/${topic['id']}', {
          'is_active': true,
        });
      }
      if (mounted) await _load();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: _load,
    child: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Text(
              'Chuyên mục diễn đàn',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            ElevatedButton.icon(
              onPressed: _busy ? null : () => _edit(),
              icon: const Icon(Icons.add),
              label: const Text('Thêm chuyên mục'),
            ),
            IconButton(
              tooltip: 'Tải lại chuyên mục',
              onPressed: _loading || _busy ? null : _load,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const Text(
          'Chuyên mục đã lưu trữ giữ nguyên bài viết cũ và không nhận bài viết mới.',
          style: TextStyle(color: AppColors.onSurfaceVariant),
        ),
        const SizedBox(height: 24),
        if (_loading || _busy) const LinearProgressIndicator(),
        if (_error != null)
          AdminErrorPanel(error: _error!, onRetry: _load)
        else if (!_loading && _topics.isEmpty)
          const AdminEmptyState(
            title: 'Chưa có chuyên mục',
            message: 'Thêm chuyên mục đầu tiên để thành viên bắt đầu đăng bài.',
          )
        else if (!_loading)
          ..._topics.map(
            (topic) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        topic['name']?.toString() ?? '',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if ((topic['description']?.toString() ?? '').isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(topic['description'].toString()),
                        ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          AdminStatusChip(
                            label: topic['is_active'] == false
                                ? 'Đã lưu trữ'
                                : 'Đang hoạt động',
                            positive: topic['is_active'] != false,
                          ),
                          Text('Thứ tự: ${topic['sort_order'] ?? 0}'),
                          TextButton.icon(
                            onPressed: _busy ? null : () => _edit(topic),
                            icon: const Icon(Icons.edit_outlined, size: 18),
                            label: const Text('Chỉnh sửa'),
                          ),
                          TextButton.icon(
                            onPressed: _busy
                                ? null
                                : () => _toggleActive(topic),
                            icon: Icon(
                              topic['is_active'] == false
                                  ? Icons.unarchive_outlined
                                  : Icons.archive_outlined,
                              size: 18,
                            ),
                            label: Text(
                              topic['is_active'] == false
                                  ? 'Mở lại'
                                  : 'Lưu trữ',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

class _TopicDialog extends StatefulWidget {
  final AdminApi api;
  final Map<String, dynamic>? topic;
  const _TopicDialog({required this.api, this.topic});
  @override
  State<_TopicDialog> createState() => _TopicDialogState();
}

class _TopicDialogState extends State<_TopicDialog> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(
    text: widget.topic?['name']?.toString() ?? '',
  );
  late final _description = TextEditingController(
    text: widget.topic?['description']?.toString() ?? '',
  );
  late final _order = TextEditingController(
    text: widget.topic?['sort_order']?.toString() ?? '0',
  );
  bool _busy = false;
  String? _error;
  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _order.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final body = {
        'name': _name.text.trim(),
        'description': _description.text.trim(),
        'icon': widget.topic?['icon'] ?? 'forum',
        'sort_order': int.parse(_order.text.trim()),
      };
      if (widget.topic == null) {
        await widget.api.post('/admin/forum/topics', body);
      } else {
        await widget.api.patch(
          '/admin/forum/topics/${widget.topic!['id']}',
          body,
        );
      }
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_busy,
    child: AlertDialog(
      title: Text(
        widget.topic == null ? 'Thêm chuyên mục' : 'Chỉnh sửa chuyên mục',
      ),
      content: SizedBox(
        width: 480,
        child: Form(
          key: _form,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _name,
                  enabled: !_busy,
                  maxLength: 100,
                  decoration: const InputDecoration(
                    labelText: 'Tên chuyên mục',
                  ),
                  validator: (value) => (value?.trim().isEmpty ?? true)
                      ? 'Nhập tên chuyên mục.'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _description,
                  enabled: !_busy,
                  maxLines: 4,
                  minLines: 2,
                  maxLength: 2000,
                  decoration: const InputDecoration(labelText: 'Mô tả'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _order,
                  enabled: !_busy,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Thứ tự hiển thị',
                  ),
                  validator: (value) {
                    final order = int.tryParse(value?.trim() ?? '');
                    return order == null || order < 0 || order > 10000
                        ? 'Nhập số nguyên từ 0 đến 10000.'
                        : null;
                  },
                ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Text(
                      _error!,
                      style: const TextStyle(color: AppColors.error),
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
        ElevatedButton(
          onPressed: _busy ? null : _save,
          child: Text(_busy ? 'Đang lưu…' : 'Lưu chuyên mục'),
        ),
      ],
    ),
  );
}
