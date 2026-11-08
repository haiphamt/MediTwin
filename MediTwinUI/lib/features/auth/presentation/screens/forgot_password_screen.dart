import 'package:flutter/material.dart';

/// Reset requires the MediTwin recovery API; never send users to Firebase Auth.
class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Khôi phục mật khẩu')),
    body: const SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(24),
        child: Text(
          'Khôi phục mật khẩu MediTwin chưa được mở. Vui lòng liên hệ bộ phận hỗ trợ của MediTwin. Không gửi mật khẩu qua email hoặc tin nhắn.',
        ),
      ),
    ),
  );
}
