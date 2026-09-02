import 'package:flutter/material.dart';

/// admin_settings - cấu trúc rỗng, ưu tiên THẤP (SỬA 4)
class AdminSettingsScreen extends StatelessWidget {
  const AdminSettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cài đặt Hệ thống')),
      body: const Center(child: Text('Cài đặt - Đang phát triển')),
    );
  }
}
