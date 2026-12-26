import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../widgets/lab_result_card.dart';
import '../widgets/health_dropdown_menu.dart';
import '../providers/health_records_provider.dart';

class LabResultsScreen extends ConsumerStatefulWidget {
  final ValueChanged<HealthViewType> onSwitchView;

  const LabResultsScreen({super.key, required this.onSwitchView});

  @override
  ConsumerState<LabResultsScreen> createState() => _LabResultsScreenState();
}

class _LabResultsScreenState extends ConsumerState<LabResultsScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final labResultsAsync = ref.watch(labResultsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n?.labResultsTitle ?? 'Kết quả xét nghiệm'),
        centerTitle: true,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: () => context.push('/add-lab-result'),
          ),
          HealthDropdownMenu(
            currentView: HealthViewType.lab,
            onSelected: widget.onSwitchView,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(labResultsProvider.notifier).loadLabResults(),
        child: labResultsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(l10n?.errorLoadingData ?? 'Lỗi tải kết quả xét nghiệm'),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () =>
                      ref.read(labResultsProvider.notifier).loadLabResults(),
                  child: Text(l10n?.retry ?? 'Thử lại'),
                ),
              ],
            ),
          ),
          data: (results) {
            if (results.isEmpty) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 64.0,
                      horizontal: 24.0,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.science_outlined,
                          size: 64,
                          color: theme.colorScheme.onSurfaceVariant.withValues(
                            alpha: 0.5,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          l10n?.emptyLabResults ??
                              'Chưa có kết quả xét nghiệm nào',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Nhấn vào biểu tượng "+" để thêm kết quả xét nghiệm.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }

            return ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: results.length,
              itemBuilder: (context, index) {
                final item = results[index];
                final formattedDate = DateFormat(
                  'dd/MM/yyyy',
                ).format(item.date);
                return LabResultCard(
                  key: ValueKey('lab_result_${item.id}'),
                  title: item.title,
                  date: formattedDate,
                  summary: item.summary,
                  status: item.status,
                  doctorName: item.doctorName,
                  labCenter: item.labCenter,
                  onDelete: () => _confirmDelete(context, item.id),
                );
              },
            );
          },
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, String id) {
    final l10n = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(l10n?.delete ?? 'Xác nhận xóa'),
          content: Text('${l10n?.confirm ?? "Bạn có chắc muốn xóa"}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n?.cancel ?? 'Hủy'),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              onPressed: () async {
                Navigator.pop(context);
                try {
                  await ref
                      .read(labResultsProvider.notifier)
                      .deleteLabResult(id);
                } catch (error) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(
                    this.context,
                  ).showSnackBar(SnackBar(content: Text(error.toString())));
                  return;
                }
                if (mounted) {
                  ScaffoldMessenger.of(this.context).showSnackBar(
                    SnackBar(
                      content: Text(
                        l10n?.success ??
                            'Đã xóa kết quả xét nghiệm thành công.',
                      ),
                      backgroundColor: Colors.redAccent,
                    ),
                  );
                }
              },
              child: Text(
                l10n?.delete ?? 'Xóa',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }
}
