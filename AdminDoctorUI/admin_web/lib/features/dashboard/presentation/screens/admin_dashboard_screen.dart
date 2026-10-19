import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/admin_api.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/admin_data_widgets.dart';

class AdminDashboardScreen extends ConsumerStatefulWidget {
  final VoidCallback? onNavigateToDoctors;
  final ValueChanged<int>? onNavigateToTab;
  const AdminDashboardScreen({
    super.key,
    this.onNavigateToDoctors,
    this.onNavigateToTab,
  });
  @override
  ConsumerState<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  Map<String, dynamic>? _counts;
  String? _error;
  bool _loading = true;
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
      final data = await ref
          .read(adminApiProvider)
          .get('/admin/forum/overview');
      if (mounted) {
        setState(() => _counts = Map<String, dynamic>.from(data as Map));
      }
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: _load,
    child: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          'Cộng đồng MediTwin',
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        const Text(
          'Theo dõi hoạt động và xử lý các yêu cầu cần chú ý.',
          style: TextStyle(color: AppColors.onSurfaceVariant),
        ),
        const SizedBox(height: 24),
        if (_loading) const LinearProgressIndicator(),
        if (_error != null)
          AdminErrorPanel(error: _error!, onRetry: _load)
        else if (!_loading && _counts != null)
          Card(
            child: Column(
              children: [
                for (final row in [
                  (
                    'Báo cáo chờ xử lý',
                    'pending_reports',
                    Icons.shield_outlined,
                    2,
                  ),
                  (
                    'Hồ sơ bác sĩ chờ xác minh',
                    'pending_doctors',
                    Icons.medical_services_outlined,
                    1,
                  ),
                  (
                    'Chuyên mục đang hoạt động',
                    'topics',
                    Icons.category_outlined,
                    3,
                  ),
                  ('Bài viết', 'posts', Icons.article_outlined, -1),
                  ('Bình luận', 'comments', Icons.chat_bubble_outline, -1),
                ])
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    leading: Icon(row.$3, color: AppColors.primary),
                    title: Text(row.$1),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${_counts![row.$2]}',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (row.$4 >= 0)
                          const Padding(
                            padding: EdgeInsets.only(left: 12),
                            child: Icon(Icons.chevron_right),
                          ),
                      ],
                    ),
                    onTap: row.$4 >= 0
                        ? () => widget.onNavigateToTab?.call(row.$4)
                        : null,
                  ),
              ],
            ),
          ),
        const SizedBox(height: 16),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: _loading ? null : _load,
            icon: const Icon(Icons.refresh),
            label: const Text('Cập nhật số liệu'),
          ),
        ),
      ],
    ),
  );
}
