import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../l10n/app_localizations.dart';
import '../widgets/health_dropdown_menu.dart';
import '../providers/health_records_provider.dart';
import '../../domain/models/vaccine_model.dart';

class VaccinesScreen extends ConsumerStatefulWidget {
  final ValueChanged<HealthViewType> onSwitchView;

  const VaccinesScreen({super.key, required this.onSwitchView});

  @override
  ConsumerState<VaccinesScreen> createState() => _VaccinesScreenState();
}

class _VaccinesScreenState extends ConsumerState<VaccinesScreen> {
  @override
  Widget build(BuildContext context) {
    final vaccinesAsync = ref.watch(vaccinesProvider);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n?.vaccinesTitle ?? 'Tiêm chủng'),
        centerTitle: true,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: () => context.push('/add-vaccine'),
          ),
          HealthDropdownMenu(
            currentView: HealthViewType.vaccine,
            onSelected: widget.onSwitchView,
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'create_vaccine_fab',
        onPressed: () => context.push('/add-vaccine'),
        icon: const Icon(Icons.vaccines_rounded, color: Colors.white, size: 20),
        label: Text(
          l10n?.addVaccineTitle ?? 'Thêm lịch tiêm chủng',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.2,
          ),
        ),
        backgroundColor: const Color(0xFFE11D48),
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(vaccinesProvider.notifier).loadVaccines(),
        child: vaccinesAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(l10n?.errorLoadingData ?? 'Lỗi tải danh sách tiêm chủng'),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () =>
                      ref.read(vaccinesProvider.notifier).loadVaccines(),
                  child: Text(l10n?.retry ?? 'Thử lại'),
                ),
              ],
            ),
          ),
          data: (vaccines) {
            final schedules = vaccines.where((v) => v.isScheduled).toList();
            final history = vaccines.where((v) => !v.isScheduled).toList();

            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                _buildSectionHeader(
                  context,
                  l10n?.vaccineScheduleTitle ?? 'Lịch hẹn tiêm chủng',
                ),
                const SizedBox(height: 8),
                _buildVaccineList(context, schedules),
                const SizedBox(height: 16),
                _buildSectionHeader(
                  context,
                  l10n?.vaccineHistoryTitle ?? 'Lịch sử tiêm chủng',
                ),
                const SizedBox(height: 8),
                _buildVaccineList(context, history),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildVaccineList(BuildContext context, List<VaccineModel> vaccines) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    if (vaccines.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.vaccines_outlined,
                size: 48,
                color: theme.colorScheme.onSurfaceVariant.withValues(
                  alpha: 0.5,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l10n?.emptyVaccines ?? 'Chưa có dữ liệu',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: vaccines.map((vax) {
        final formattedDate = DateFormat('dd/MM/yyyy').format(vax.date);
        return Card(
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 12),
          color: theme.colorScheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusCard),
            side: const BorderSide(color: AppColors.border, width: 1),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            leading: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha(20),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.vaccines_rounded,
                color: AppColors.primary,
              ),
            ),
            title: Text(
              vax.name,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(vax.dose, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 4),
                  Text(
                    '${l10n?.date ?? "Ngày"}: $formattedDate',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            onTap: () => _showVaccineDetail(context, vax),
          ),
        );
      }).toList(),
    );
  }

  void _showVaccineDetail(BuildContext context, VaccineModel vaccine) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final formattedDate = DateFormat('dd/MM/yyyy').format(vaccine.date);

    showModalBottomSheet(
      context: context,
      backgroundColor: theme.colorScheme.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppConstants.radiusBottomSheet),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n?.vaccineDetailTitle ?? 'Chi tiết tiêm chủng',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withAlpha(20),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.vaccines_rounded,
                        color: AppColors.primary,
                      ),
                    ),
                    title: Text(
                      vaccine.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    subtitle: Text(vaccine.dose),
                  ),
                  const Divider(height: 32),
                  _buildDetailRow(
                    context,
                    l10n?.status ?? 'Trạng thái',
                    vaccine.isScheduled
                        ? (l10n?.statusScheduled ?? 'Hẹn lịch tiêm')
                        : (l10n?.statusCompleted ?? 'Đã tiêm'),
                  ),
                  _buildDetailRow(
                    context,
                    l10n?.date ?? 'Ngày thực hiện',
                    formattedDate,
                  ),
                  _buildDetailRow(
                    context,
                    l10n?.location ?? 'Nơi tiêm',
                    vaccine.location ?? (l10n?.guest ?? 'Chưa cập nhật'),
                  ),
                  _buildDetailRow(
                    context,
                    l10n?.batchNumber ?? 'Số lô (Batch)',
                    vaccine.batch ?? (l10n?.guest ?? 'Chưa cập nhật'),
                  ),
                  _buildDetailRow(
                    context,
                    l10n?.doctor ?? 'Bác sĩ thực hiện',
                    vaccine.doctor ?? (l10n?.guest ?? 'Chưa cập nhật'),
                  ),
                  _buildDetailRow(
                    context,
                    l10n?.reactions ?? 'Phản ứng sau tiêm',
                    vaccine.reactions ?? (l10n?.emptyReminders ?? 'Không có'),
                  ),
                  const Divider(height: 32),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: const BorderSide(color: AppColors.error),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    icon: const Icon(Icons.delete_outline_rounded),
                    label: Text(
                      l10n?.delete ?? 'Xóa lịch sử tiêm chủng',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    onPressed: () => _confirmDelete(context, vaccine.id),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _confirmDelete(BuildContext context, String id) {
    final l10n = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(l10n?.delete ?? 'Xác nhận xóa'),
          content: Text('${l10n?.confirm ?? "Bạn có chắc chắn muốn xóa"}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n?.cancel ?? 'Hủy'),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              onPressed: () async {
                Navigator.pop(context); // Close dialog
                Navigator.pop(context); // Close bottom sheet
                await ref.read(vaccinesProvider.notifier).deleteVaccine(id);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        l10n?.success ?? 'Đã xóa thông tin tiêm chủng.',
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

  Widget _buildDetailRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary)),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
