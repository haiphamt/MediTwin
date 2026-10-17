import 'package:flutter/material.dart';

import '../../../../core/shared_widgets/primary_button.dart';
import 'dart:math' as math;
import '../../../../l10n/app_localizations.dart';

class ShareRecordBottomSheet extends StatefulWidget {
  final Function(String) onShare;

  const ShareRecordBottomSheet({super.key, required this.onShare});

  @override
  State<ShareRecordBottomSheet> createState() => _ShareRecordBottomSheetState();
}

class _ShareRecordBottomSheetState extends State<ShareRecordBottomSheet> {
  int _selectedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final isEn = Localizations.localeOf(context).languageCode == 'en';

    final records = [
      {
        'type': 'prescription',
        'title': 'Đơn thuốc: Viêm họng cấp',
        'subtitle': 'Bác sĩ kê: BS. Trần Văn A · 3 loại thuốc',
        'content': '[Đơn thuốc] Viêm họng cấp (BS. Trần Văn A)',
        'icon': Icons.receipt_long_rounded,
      },
      {
        'type': 'prescription',
        'title': 'Đơn thuốc: Cảm cúm mùa',
        'subtitle': 'Bác sĩ kê: BS. Mai Anh Tuấn · 2 loại thuốc',
        'content': '[Đơn thuốc] Cảm cúm mùa (BS. Mai Anh Tuấn)',
        'icon': Icons.receipt_long_rounded,
      },
      {
        'type': 'lab',
        'title':
            l10n?.communityBloodTestRecord ??
            (isEn ? 'Blood Test Results' : 'Xét nghiệm máu tổng quát'),
        'subtitle': 'Ngày khám: 10/07/2026 · BV Đa khoa Tâm Anh',
        'content': '[Xét nghiệm] Kết quả Xét nghiệm máu tổng quát (10/07/2026)',
        'icon': Icons.biotech_rounded,
      },
      {
        'type': 'lab',
        'title':
            l10n?.communityUltrasoundRecord ??
            (isEn ? 'Abdominal Ultrasound' : 'Siêu âm ổ bụng tổng quát'),
        'subtitle': 'Ngày khám: 15/06/2026 · Phòng khám Đa khoa Quốc tế',
        'content': '[Xét nghiệm] Kết quả Siêu âm ổ bụng (15/06/2026)',
        'icon': Icons.document_scanner_rounded,
      },
    ];

    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: math.max(0.0, MediaQuery.of(context).viewInsets.bottom) + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              l10n?.communityShareRecord ??
                  (isEn ? 'Share Medical Record' : 'Chia sẻ hồ sơ y tế'),
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              l10n?.communityShareRecordDesc ??
                  (isEn
                      ? 'Select the medical record you want to send in this conversation.'
                      : 'Chọn hồ sơ y tế bạn muốn gửi vào cuộc trò chuyện này.'),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: records.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = records[index];
                final isSelected = _selectedIndex == index;
                return InkWell(
                  onTap: () => setState(() => _selectedIndex = index),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? theme.colorScheme.primary.withValues(alpha: 0.08)
                          : theme.colorScheme.onSurface.withValues(alpha: 0.03),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected
                            ? theme.colorScheme.primary
                            : Colors.transparent,
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? theme.colorScheme.primary.withValues(
                                    alpha: 0.15,
                                  )
                                : theme.colorScheme.onSurface.withValues(
                                    alpha: 0.06,
                                  ),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            item['icon'] as IconData,
                            color: isSelected
                                ? theme.colorScheme.primary
                                : theme.colorScheme.onSurfaceVariant,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item['title'] as String,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: isSelected
                                      ? theme.colorScheme.primary
                                      : theme.colorScheme.onSurface,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 3),
                              Text(
                                item['subtitle'] as String,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        if (isSelected)
                          Icon(
                            Icons.check_circle_rounded,
                            color: theme.colorScheme.primary,
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: PrimaryButton(
                text: isEn ? 'Share Now' : 'Chia sẻ ngay',
                onPressed: () {
                  if (_selectedIndex >= 0) {
                    Navigator.pop(context);
                    widget.onShare(
                      records[_selectedIndex]['content'] as String,
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
