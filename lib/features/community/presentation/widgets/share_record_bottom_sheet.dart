import 'package:flutter/material.dart';

import '../../../../core/shared_widgets/primary_button.dart';

class ShareRecordBottomSheet extends StatefulWidget {
  final Function(String) onShare;

  const ShareRecordBottomSheet({super.key, required this.onShare});

  @override
  State<ShareRecordBottomSheet> createState() => _ShareRecordBottomSheetState();
}

class _ShareRecordBottomSheetState extends State<ShareRecordBottomSheet> {
  int _selectedIndex = -1;
  final List<String> _records = [
    'Tá»§ thuá»‘c hiá»‡n táº¡i',
    'Káº¿t quáº£ XÃ©t nghiá»‡m mÃ¡u (10/07/2026)',
    'Káº¿t quáº£ SiÃªu Ã¢m á»• bá»¥ng (15/06/2026)',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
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
            'Chia sáº» há»“ sÆ¡ y táº¿',
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Chá»n há»“ sÆ¡ y táº¿ báº¡n muá»‘n gá»­i vÃ o cuá»™c trÃ² chuyá»‡n nÃ y.',
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 24),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _records.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final isSelected = _selectedIndex == index;
              return InkWell(
                onTap: () => setState(() => _selectedIndex = index),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isSelected ? theme.colorScheme.primaryContainer : theme.colorScheme.onSurface.withOpacity(0.04),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? theme.colorScheme.primary : Colors.transparent,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.description_rounded,
                        color: isSelected ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          _records[index],
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            color: isSelected ? theme.colorScheme.onPrimaryContainer : theme.colorScheme.onSurface,
                          ),
                        ),
                      ),
                      if (isSelected)
                        Icon(Icons.check_circle_rounded, color: theme.colorScheme.primary),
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
              text: 'Chia sáº» ngay',
              onPressed: () {
                if (_selectedIndex >= 0) {
                  Navigator.pop(context);
                  widget.onShare(_records[_selectedIndex]);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
