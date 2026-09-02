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
      l10n?.communityCurrentCabinet ??
          (isEn ? 'Current Medicine Cabinet' : 'Tủ thuốc hiện tại'),
      l10n?.communityBloodTestRecord ??
          (isEn
              ? 'Blood Test Results (10/07/2026)'
              : 'Kết quả Xét nghiệm máu (10/07/2026)'),
      l10n?.communityUltrasoundRecord ??
          (isEn
              ? 'Abdominal Ultrasound Results (15/06/2026)'
              : 'Kết quả Siêu âm ổ bụng (15/06/2026)'),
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
                final isSelected = _selectedIndex == index;
                return InkWell(
                  onTap: () => setState(() => _selectedIndex = index),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? theme.colorScheme.primaryContainer
                          : theme.colorScheme.onSurface.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? theme.colorScheme.primary
                            : Colors.transparent,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.description_rounded,
                          color: isSelected
                              ? theme.colorScheme.primary
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            records[index],
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: isSelected
                                  ? theme.colorScheme.onPrimaryContainer
                                  : theme.colorScheme.onSurface,
                            ),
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
              height: 56,
              child: PrimaryButton(
                text: isEn ? 'Share Now' : 'Chia sẻ ngay',
                onPressed: () {
                  if (_selectedIndex >= 0) {
                    Navigator.pop(context);
                    widget.onShare(records[_selectedIndex]);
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
