import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/shared_widgets/app_text_field.dart';
import '../../../../core/shared_widgets/primary_button.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/app_validators.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _hasAttemptedSubmit = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _handleRegister() async {
    setState(() {
      _hasAttemptedSubmit = true;
    });

    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    // Mock network request
    await Future.delayed(const Duration(seconds: 1));

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Đăng ký tài khoản thành công! Vui lòng đăng nhập.'),
        backgroundColor: Colors.green,
      ),
    );

    context.pop(); // Go back to login screen
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: const Text('Đăng ký tài khoản', style: TextStyle(fontWeight: FontWeight.w600)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 16),
                AppTextField(
                  enabled: !_isLoading,
                  controller: _nameController,
                  label: 'Họ và tên *',
                  hintText: 'Nhập họ và tên',
                  prefixIcon: const Icon(Icons.person_rounded),
                  autovalidateMode: _hasAttemptedSubmit ? AutovalidateMode.always : AutovalidateMode.onUserInteraction,
                  validator: (val) => AppValidators.required(val, message: 'Vui lòng nhập họ và tên.'),
                ),
                const SizedBox(height: 20),
                AppTextField(
                  enabled: !_isLoading,
                  controller: _phoneController,
                  label: 'Số điện thoại *',
                  hintText: 'Nhập số điện thoại',
                  keyboardType: TextInputType.phone,
                  prefixIcon: const Icon(Icons.phone_rounded),
                  autovalidateMode: _hasAttemptedSubmit ? AutovalidateMode.always : AutovalidateMode.onUserInteraction,
                  validator: AppValidators.phone,
                ),
                const SizedBox(height: 20),
                AppTextField(
                  enabled: !_isLoading,
                  controller: _passwordController,
                  label: 'Mật khẩu *',
                  hintText: 'Nhập mật khẩu (tối thiểu 6 ký tự)',
                  obscureText: _obscurePassword,
                  prefixIcon: const Icon(Icons.lock_rounded),
                  autovalidateMode: _hasAttemptedSubmit ? AutovalidateMode.always : AutovalidateMode.onUserInteraction,
                  validator: (val) {
                    final reqErr = AppValidators.required(val, message: 'Vui lòng nhập mật khẩu.');
                    if (reqErr != null) return reqErr;
                    if (val!.length < 6) return 'Mật khẩu phải dài ít nhất 6 ký tự.';
                    return null;
                  },
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                      color: AppColors.textSecondary,
                    ),
                    onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
                const SizedBox(height: 20),
                AppTextField(
                  enabled: !_isLoading,
                  controller: _confirmPasswordController,
                  label: 'Xác nhận mật khẩu *',
                  hintText: 'Nhập lại mật khẩu',
                  obscureText: _obscureConfirmPassword,
                  prefixIcon: const Icon(Icons.lock_clock_rounded),
                  autovalidateMode: _hasAttemptedSubmit ? AutovalidateMode.always : AutovalidateMode.onUserInteraction,
                  validator: (val) {
                    if (val != _passwordController.text) {
                      return 'Mật khẩu xác nhận không trùng khớp.';
                    }
                    return null;
                  },
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirmPassword ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                      color: AppColors.textSecondary,
                    ),
                    onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                  ),
                ),
                const SizedBox(height: 40),
                PrimaryButton(
                  text: 'Đăng ký',
                  isLoading: _isLoading,
                  onPressed: _handleRegister,
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
