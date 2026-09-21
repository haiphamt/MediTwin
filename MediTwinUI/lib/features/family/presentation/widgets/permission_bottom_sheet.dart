import 'package:flutter/material.dart';
import '../../../../core/shared_widgets/primary_button.dart';
import 'dart:math' as math;
import '../../domain/models/family_member_model.dart';

class PermissionBottomSheet extends StatefulWidget {
  final FamilyMemberModel member;

  const PermissionBottomSheet({super.key, required this.member});

  @override
  State<PermissionBottomSheet> createState() => _PermissionBottomSheetState();
}

class _PermissionBottomSheetState extends State<PermissionBottomSheet> {
  late bool _canViewMedicine;
  late bool _canViewLabs;

  Color _parseHexColor(String hex) {
    final buffer = StringBuffer();
    if (hex.length == 6 || hex.length == 7) buffer.write('ff');
    buffer.write(hex.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString(), radix: 16));
  }

  @override
  void initState() {
    super.initState();
    _canViewMedicine = widget.member.canViewMedicine;
    _canViewLabs = widget.member.canViewLabs;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final avatarColor = _parseHexColor(widget.member.avatarColorHex);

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
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: avatarColor,
                  child: Text(
                    widget.member.name.isNotEmpty
                        ? widget.member.name.substring(0, 1)
                        : '',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Phân quyền cho ${widget.member.name}',
                        style: theme.textTheme.titleLarge,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Material(
              color: Colors.transparent,
              child: Column(
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Xem Tủ thuốc & Đơn thuốc',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: const Text(
                      'Cho phép thành viên này xem các loại thuốc bạn đang dùng',
                    ),
                    value: _canViewMedicine,
                    onChanged: (val) => setState(() => _canViewMedicine = val),
                    activeThumbColor: theme.colorScheme.primary,
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Xem Kết quả xét nghiệm',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: const Text(
                      'Cho phép thành viên này xem hồ sơ xét nghiệm của bạn',
                    ),
                    value: _canViewLabs,
                    onChanged: (val) => setState(() => _canViewLabs = val),
                    activeThumbColor: theme.colorScheme.primary,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: PrimaryButton(
                text: 'Lưu thay đổi',
                onPressed: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Đã cập nhật quyền truy cập')),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
