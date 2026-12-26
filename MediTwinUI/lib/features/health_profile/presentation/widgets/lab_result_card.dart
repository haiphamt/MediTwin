import 'package:flutter/material.dart';
import '../../../../l10n/app_localizations.dart';

class LabResultCard extends StatelessWidget {
  const LabResultCard({
    super.key,
    required this.title,
    required this.date,
    required this.summary,
    required this.status,
    this.doctorName,
    this.labCenter,
    this.onDelete,
  });

  final String title, date, summary, status;
  final String? doctorName, labCenter;
  final VoidCallback? onDelete;

  String _statusText(AppLocalizations? l10n) => switch (status) {
    'Bất thường' || 'Abnormal' => l10n?.statusWarning ?? 'Bất thường',
    'Bình thường' || 'Normal' => l10n?.statusNormal ?? 'Bình thường',
    _ => 'Chưa phân loại',
  };

  void _details(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text('$date · ${_statusText(l10n)}'),
              if (labCenter?.isNotEmpty ?? false) Text(labCenter!),
              if (doctorName?.isNotEmpty ?? false) Text(doctorName!),
              if (summary.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(summary),
              ],
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                children: [
                  if (onDelete != null)
                    OutlinedButton.icon(
                      icon: const Icon(Icons.delete_outline),
                      label: Text(l10n?.delete ?? 'Xóa'),
                      onPressed: () {
                        Navigator.pop(context);
                        onDelete!();
                      },
                    ),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Đóng'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      leading: const Icon(Icons.science_outlined),
      title: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Text('$date · ${_statusText(AppLocalizations.of(context))}'),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => _details(context),
    ),
  );
}
