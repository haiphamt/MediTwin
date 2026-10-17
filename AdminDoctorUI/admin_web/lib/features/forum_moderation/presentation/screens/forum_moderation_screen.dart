import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/admin_api.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/admin_data_widgets.dart';

class ForumModerationScreen extends ConsumerStatefulWidget {
  const ForumModerationScreen({super.key});
  @override
  ConsumerState<ForumModerationScreen> createState() =>
      _ForumModerationScreenState();
}

class _ForumModerationScreenState extends ConsumerState<ForumModerationScreen> {
  List<Map<String, dynamic>> _reports = [];
  String _status = 'pending';
  String _type = '';
  String? _error;
  String? _busyId;
  bool _loading = true;
  int _offset = 0;
  int _requestId = 0;
  static const _limit = 30;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final requestId = ++_requestId;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await ref
          .read(adminApiProvider)
          .get(
            '/admin/forum/reports',
            query: {
              'status': _status,
              if (_type.isNotEmpty) 'type': _type,
              'offset': '$_offset',
              'limit': '$_limit',
            },
          );
      if (!mounted || requestId != _requestId) return;
      setState(
        () => _reports = (data as List)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList(),
      );
    } catch (error) {
      if (mounted && requestId == _requestId) {
        setState(() => _error = error.toString());
      }
    } finally {
      if (mounted && requestId == _requestId) setState(() => _loading = false);
    }
  }

  Future<void> _resolve(Map<String, dynamic> report, String action) async {
    final hide = action == 'hide';
    final note = await askAdminReason(
      context,
      title: hide ? 'Ẩn nội dung vi phạm?' : 'Bỏ qua báo cáo?',
      description: hide
          ? 'Nội dung sẽ bị ẩn khỏi cộng đồng. Lý do được lưu trong lịch sử kiểm duyệt.'
          : 'Báo cáo được đánh dấu đã xem xét; nội dung vẫn hiển thị.',
      action: hide ? 'Ẩn nội dung' : 'Bỏ qua báo cáo',
    );
    if (note == null || !mounted) return;
    final id = report['id'].toString();
    setState(() => _busyId = id);
    try {
      await ref
          .read(adminApiProvider)
          .post('/admin/forum/reports/$id/resolve', {
            'action': action,
            'note': note,
            'expected_target_updated_at': report['target_updated_at'],
          });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            hide
                ? 'Đã ẩn nội dung và lưu kết quả xử lý.'
                : 'Đã bỏ qua báo cáo.',
          ),
        ),
      );
      await _load();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
        if (error is AdminApiException && error.statusCode == 409) {
          await _load();
        }
      }
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: _load,
    child: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text(
          'Xem nội dung và lý do báo cáo trước khi xử lý. Mỗi quyết định đều được lưu lại.',
          style: TextStyle(color: AppColors.onSurfaceVariant),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 8,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final entry in {
              'pending': 'Chờ xử lý',
              'resolved': 'Đã ẩn nội dung',
              'dismissed': 'Đã bỏ qua',
            }.entries)
              ChoiceChip(
                label: Text(entry.value),
                selected: _status == entry.key,
                onSelected: _busyId != null
                    ? null
                    : (_) {
                        setState(() {
                          _status = entry.key;
                          _offset = 0;
                        });
                        _load();
                      },
              ),
            SizedBox(
              width: 180,
              child: DropdownButtonFormField<String>(
                initialValue: _type,
                decoration: const InputDecoration(labelText: 'Loại nội dung'),
                items: const [
                  DropdownMenuItem(value: '', child: Text('Tất cả')),
                  DropdownMenuItem(value: 'post', child: Text('Bài viết')),
                  DropdownMenuItem(value: 'comment', child: Text('Bình luận')),
                ],
                onChanged: _busyId != null
                    ? null
                    : (value) {
                        setState(() {
                          _type = value ?? '';
                          _offset = 0;
                        });
                        _load();
                      },
              ),
            ),
            IconButton(
              tooltip: 'Tải lại báo cáo',
              onPressed: _loading || _busyId != null ? null : _load,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        const SizedBox(height: 24),
        if (_loading) const LinearProgressIndicator(),
        if (_error != null)
          AdminErrorPanel(error: _error!, onRetry: _load)
        else if (!_loading && _reports.isEmpty)
          const AdminEmptyState(
            title: 'Không có báo cáo trong bộ lọc này',
            message: 'Báo cáo do thành viên gửi sẽ xuất hiện tại đây.',
          )
        else if (!_loading)
          ..._reports.map(_reportCard),
        if (!_loading && _error == null)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Wrap(
              spacing: 16,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                OutlinedButton(
                  onPressed: _offset > 0 && _busyId == null
                      ? () {
                          setState(() => _offset -= _limit);
                          _load();
                        }
                      : null,
                  child: const Text('Trang trước'),
                ),
                Text('Trang ${_offset ~/ _limit + 1}'),
                OutlinedButton(
                  onPressed: _reports.length == _limit && _busyId == null
                      ? () {
                          setState(() => _offset += _limit);
                          _load();
                        }
                      : null,
                  child: const Text('Trang sau'),
                ),
              ],
            ),
          ),
      ],
    ),
  );

  Widget _reportCard(Map<String, dynamic> report) {
    final author = report['author'] as Map?;
    final reporter = report['reporter'] as Map?;
    final pending = report['status'] == 'pending';
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Icon(
                    report['target_type'] == 'comment'
                        ? Icons.chat_bubble_outline
                        : Icons.article_outlined,
                    color: AppColors.primary,
                  ),
                  Text(
                    report['target_type'] == 'comment'
                        ? 'Báo cáo bình luận'
                        : 'Báo cáo bài viết',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    adminDate(report['created_at']),
                    style: const TextStyle(color: AppColors.onSurfaceVariant),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if ((report['title']?.toString() ?? '').isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: SelectableText(
                    report['title'].toString(),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ),
              SelectableText(
                report['content']?.toString() ?? 'Nội dung đã bị xóa.',
              ),
              const SizedBox(height: 16),
              Text(
                'Tác giả: ${author?['display_name'] ?? 'Tài khoản không còn hoạt động'}',
              ),
              Text(
                'Người báo cáo: ${reporter?['display_name'] ?? 'Tài khoản không còn hoạt động'}',
                style: const TextStyle(color: AppColors.onSurfaceVariant),
              ),
              const Divider(height: 32),
              Text(
                'Lý do: ${report['reason'] ?? ''}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              if (!pending) ...[
                const SizedBox(height: 8),
                Text(
                  'Kết quả: ${report['status'] == 'resolved' ? 'Đã ẩn nội dung' : 'Đã bỏ qua'} · ${adminDate(report['resolved_at'])}',
                ),
                if ((report['resolution_note']?.toString() ?? '').isNotEmpty)
                  Text('Ghi chú: ${report['resolution_note']}'),
              ],
              if (pending) ...[
                const SizedBox(height: 20),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _busyId == null
                          ? () => _resolve(report, 'hide')
                          : null,
                      icon: const Icon(Icons.visibility_off_outlined, size: 18),
                      label: const Text('Ẩn nội dung'),
                    ),
                    OutlinedButton(
                      onPressed: _busyId == null
                          ? () => _resolve(report, 'dismiss')
                          : null,
                      child: const Text('Bỏ qua báo cáo'),
                    ),
                    if (_busyId == report['id'].toString())
                      const Padding(
                        padding: EdgeInsets.all(8),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
