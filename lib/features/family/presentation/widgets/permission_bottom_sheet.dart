import 'package:flutter/material.dart';

import '../../../../core/shared_widgets/primary_button.dart';

class PermissionBottomSheet extends StatefulWidget {
  final Map<String, dynamic> member;

  const PermissionBottomSheet({super.key, required this.member});

  @override
  State<PermissionBottomSheet> createState() => _PermissionBottomSheetState();
}

class _PermissionBottomSheetState extends State<PermissionBottomSheet> {
  bool _canViewMedicine = true;
  bool _canViewLabs = false;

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
          Row(
            children: [
              CircleAvatar(
                backgroundColor: widget.member['avatarColor'],
                child: Text(
                  widget.member['name'].substring(0, 1),
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PhÃ¢n quyá»n cho ${widget.member['name']}',
                      style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Xem Tá»§ thuá»‘c & ÄÆ¡n thuá»‘c', style: TextStyle(fontWeight: FontWeight.w600)),
            subtitle: const Text('Cho phÃ©p thÃ nh viÃªn nÃ y xem cÃ¡c loáº¡i thuá»‘c báº¡n Ä‘ang dÃ¹ng'),
            value: _canViewMedicine,
            onChanged: (val) => setState(() => _canViewMedicine = val),
            activeColor: theme.colorScheme.primary,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Xem Káº¿t quáº£ xÃ©t nghiá»‡m', style: TextStyle(fontWeight: FontWeight.w600)),
            subtitle: const Text('Cho phÃ©p thÃ nh viÃªn nÃ y xem há»“ sÆ¡ xÃ©t nghiá»‡m cá»§a báº¡n'),
            value: _canViewLabs,
            onChanged: (val) => setState(() => _canViewLabs = val),
            activeColor: theme.colorScheme.primary,
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: PrimaryButton(
              text: 'LÆ°u thay Ä‘á»•i',
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('ÄÃ£ cáº­p nháº­t quyá»n truy cáº­p')),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
