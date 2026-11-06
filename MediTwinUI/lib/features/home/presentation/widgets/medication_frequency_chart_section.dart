import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/models/adherence_summary.dart';
import '../providers/adherence_provider.dart';

class MedicationFrequencyChartSection extends ConsumerStatefulWidget {
  const MedicationFrequencyChartSection({super.key});
  @override
  ConsumerState<MedicationFrequencyChartSection> createState() =>
      _MedicationFrequencyChartSectionState();
}

class _MedicationFrequencyChartSectionState
    extends ConsumerState<MedicationFrequencyChartSection> {
  bool _isWeekly = true;

  @override
  Widget build(BuildContext context) {
    final summary = ref.watch(adherenceProvider);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: SingleChildScrollView(
        child: summary.when(
          skipLoadingOnRefresh: false,
          loading: () => const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(),
            ),
          ),
          error: (_, _) => Column(
            children: [
              const Text('Chưa tải được dữ liệu tuân thủ.'),
              TextButton(
                onPressed: () => ref.invalidate(adherenceProvider),
                child: const Text('Thử lại'),
              ),
            ],
          ),
          data: (summary) => _chart(context, summary),
        ),
      ),
    );
  }

  Widget _chart(BuildContext context, AdherenceSummary summary) {
    final days = _isWeekly ? summary.days.skip(23).toList() : summary.days;
    final due = days.fold(0, (sum, day) => sum + day.due);
    final taken = days.fold(0, (sum, day) => sum + day.taken);
    final groups = _isWeekly
        ? days.map((d) => [d]).toList()
        : List.generate(5, (i) => days.skip(i * 6).take(6).toList());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Tuân thủ uống thuốc',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            TextButton(
              onPressed: () => setState(() => _isWeekly = !_isWeekly),
              child: Text(_isWeekly ? '7 ngày ▾' : '30 ngày ▾'),
            ),
          ],
        ),
        Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              due == 0 ? '—' : '${(100 * taken / due).round()}%',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            Text(
              due == 0 ? 'Chưa có cữ đến giờ' : '$taken/$due cữ đến giờ',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: groups.map((group) {
            final total = group.fold(0, (sum, d) => sum + d.due);
            final count = group.fold(0, (sum, d) => sum + d.taken);
            final rate = total == 0 ? 0.0 : count / total;
            final date = group.last.date;
            return Expanded(
              child: Tooltip(
                message: total == 0
                    ? 'Không có cữ đến giờ'
                    : '$count/$total cữ',
                child: Column(
                  children: [
                    SizedBox(
                      height: 36,
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: FractionallySizedBox(
                          widthFactor: 0.45,
                          heightFactor: total == 0
                              ? 0.05
                              : rate.clamp(0.05, 1.0),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: total == 0
                                  ? AppColors.border
                                  : AppColors.primary,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${date.substring(8)}/${date.substring(5, 7)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 9),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
