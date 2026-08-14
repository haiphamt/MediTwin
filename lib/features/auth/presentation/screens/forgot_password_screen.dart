import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/shared_widgets/app_text_field.dart';
import '../../../../core/shared_widgets/primary_button.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/app_validators.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  int _currentStep = 1; // 1: Send Phone, 2: Verification (OTP), 3: Reset Password
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _nextStep() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    await Future.delayed(const Duration(seconds: 1));

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    if (_currentStep == 1) {
      setState(() {
        _currentStep = 2;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã gửi mã xác minh OTP (Mã mặc định: 123456)'),
          backgroundColor: Colors.blue,
        ),
      );
    } else if (_currentStep == 2) {
      if (_otpController.text.trim() != '123456') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Mã OTP không hợp lệ. Vui lòng thử lại với 123456.'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }
      setState(() {
        _currentStep = 3;
      });
    } else if (_currentStep == 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mật khẩu của bạn đã được đặt lại thành công!'),
          backgroundColor: Colors.green,
        ),
      );
      context.pop(); // Go back to login screen
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: const Text('Khôi phục mật khẩu', style: TextStyle(fontWeight: FontWeight.w600)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () {
            if (_currentStep > 1) {
              setState(() {
                _currentStep--;
              });
            } else {
              context.pop();
            }
          },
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
                _buildProgressHeader(),
                const SizedBox(height: 40),
                if (_currentStep == 1) _buildPhoneStep(),
                if (_currentStep == 2) _buildOtpStep(),
                if (_currentStep == 3) _buildResetStep(),
                const SizedBox(height: 40),
                PrimaryButton(
                  text: _currentStep == 3 ? 'Đặt lại mật khẩu' : 'Tiếp tục',
                  isLoading: _isLoading,
                  onPressed: _nextStep,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProgressHeader() {
    return Row(
      children: [
        _buildStepIndicator(1, 'Nhập SĐT', _currentStep >= 1),
        _buildLine(_currentStep >= 2),
        _buildStepIndicator(2, 'Nhập OTP', _currentStep >= 2),
        _buildLine(_currentStep >= 3),
        _buildStepIndicator(3, 'Đổi MK', _currentStep >= 3),
      ],
    );
  }

  Widget _buildStepIndicator(int stepNumber, String label, bool isActive) {
    return Column(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive ? AppColors.primary : AppColors.background,
            border: Border.all(color: isActive ? AppColors.primary : AppColors.border, width: 2),
          ),
          alignment: Alignment.center,
          child: Text(
            '$stepNumber',
            style: TextStyle(
              color: isActive ? Colors.white : AppColors.textSecondary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: isActive ? AppColors.textPrimary : AppColors.textSecondary,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildLine(bool isActive) {
    return Expanded(
      child: Container(
        height: 2,
        color: isActive ? AppColors.primary : AppColors.border,
        margin: const EdgeInsets.only(bottom: 16),
      ),
    );
  }

  Widget _buildPhoneStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Nhập số điện thoại đăng ký',
          style: AppTypography.textTheme.headlineMedium?.copyWith(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Text(
          'Chúng tôi sẽ gửi một mã xác minh OTP gồm 6 chữ số đến số điện thoại này.',
          style: TextStyle(color: AppColors.textSecondary, height: 1.4),
        ),
        const SizedBox(height: 32),
        AppTextField(
          controller: _phoneController,
          label: 'Số điện thoại',
          hintText: 'Nhập số điện thoại',
          keyboardType: TextInputType.phone,
          prefixIcon: const Icon(Icons.phone_rounded),
          validator: AppValidators.phone,
        ),
      ],
    );
  }

  Widget _buildOtpStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Nhập mã xác minh',
          style: AppTypography.textTheme.headlineMedium?.copyWith(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'Mã xác minh đã được gửi đến số điện thoại ${_phoneController.text}. Nhập "123456" để tiếp tục.',
          style: const TextStyle(color: AppColors.textSecondary, height: 1.4),
        ),
        const SizedBox(height: 32),
        AppTextField(
          controller: _otpController,
          label: 'Mã xác minh (OTP)',
          hintText: 'Nhập 6 chữ số',
          keyboardType: TextInputType.number,
          prefixIcon: const Icon(Icons.security_rounded),
          validator: (val) {
            if (val == null || val.isEmpty) return 'Vui lòng nhập mã OTP.';
            if (val.length != 6) return 'Mã OTP phải gồm 6 chữ số.';
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildResetStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Thiết lập mật khẩu mới',
          style: AppTypography.textTheme.headlineMedium?.copyWith(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Text(
          'Mật khẩu mới của bạn phải khác các mật khẩu đã sử dụng trước đây.',
          style: const TextStyle(color: AppColors.textSecondary, height: 1.4),
        ),
        const SizedBox(height: 32),
        AppTextField(
          controller: _passwordController,
          label: 'Mật khẩu mới',
          hintText: 'Nhập mật khẩu mới',
          obscureText: _obscurePassword,
          prefixIcon: const Icon(Icons.lock_rounded),
          validator: (val) {
            if (val == null || val.isEmpty) return 'Vui lòng nhập mật khẩu mới.';
            if (val.length < 6) return 'Mật khẩu phải dài ít nhất 6 ký tự.';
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
          controller: _confirmPasswordController,
          label: 'Xác nhận mật khẩu mới',
          hintText: 'Nhập lại mật khẩu mới',
          obscureText: _obscureConfirmPassword,
          prefixIcon: const Icon(Icons.lock_clock_rounded),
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
      ],
    );
  }
}
