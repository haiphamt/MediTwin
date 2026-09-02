import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/shared_widgets/app_text_field.dart';
import '../../../../core/shared_widgets/primary_button.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/app_validators.dart';
import '../../../../l10n/app_localizations.dart';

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

  int _currentStep =
      1; // 1: Send Phone, 2: Verification (OTP), 3: Reset Password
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
    final l10n = AppLocalizations.of(context);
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
        SnackBar(
          content: Text(
            l10n?.enterOtp ?? 'Đã gửi mã xác minh OTP (Mã mặc định: 123456)',
          ),
          backgroundColor: Colors.blue,
        ),
      );
    } else if (_currentStep == 2) {
      if (_otpController.text.trim() != '123456') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l10n?.valOtpInvalid ??
                  'Mã OTP không hợp lệ. Vui lòng thử lại với 123456.',
            ),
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
        SnackBar(
          content: Text(
            l10n?.success ?? 'Mật khẩu của bạn đã được đặt lại thành công!',
          ),
          backgroundColor: Colors.green,
        ),
      );
      context.pop(); // Go back to login screen
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: Text(
          l10n?.forgotPasswordTitle ?? 'Khôi phục mật khẩu',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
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
                _buildProgressHeader(l10n),
                const SizedBox(height: 40),
                if (_currentStep == 1) _buildPhoneStep(l10n),
                if (_currentStep == 2) _buildOtpStep(l10n),
                if (_currentStep == 3) _buildResetStep(l10n),
                const SizedBox(height: 40),
                PrimaryButton(
                  text: _currentStep == 3
                      ? (l10n?.resetPassword ?? 'Đặt lại mật khẩu')
                      : (l10n?.next ?? 'Tiếp tục'),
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

  Widget _buildProgressHeader(AppLocalizations? l10n) {
    return Row(
      children: [
        _buildStepIndicator(1, l10n?.phoneNumber ?? 'SĐT', _currentStep >= 1),
        _buildLine(_currentStep >= 2),
        _buildStepIndicator(2, 'OTP', _currentStep >= 2),
        _buildLine(_currentStep >= 3),
        _buildStepIndicator(3, l10n?.password ?? 'Mật khẩu', _currentStep >= 3),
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
            border: Border.all(
              color: isActive ? AppColors.primary : AppColors.border,
              width: 2,
            ),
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

  Widget _buildPhoneStep(AppLocalizations? l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n?.forgotPasswordTitle ?? 'Nhập số điện thoại đăng ký',
          style: AppTypography.textTheme.headlineMedium?.copyWith(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n?.forgotPasswordSubtitle ??
              'Chúng tôi sẽ gửi một mã xác minh OTP gồm 6 chữ số đến số điện thoại này.',
          style: const TextStyle(color: AppColors.textSecondary, height: 1.4),
        ),
        const SizedBox(height: 32),
        AppTextField(
          controller: _phoneController,
          label: l10n?.phoneNumber ?? 'Số điện thoại',
          hintText: l10n?.phoneHint ?? 'Nhập số điện thoại',
          keyboardType: TextInputType.phone,
          validator: (val) => AppValidators.phone(val, context),
        ),
      ],
    );
  }

  Widget _buildOtpStep(AppLocalizations? l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n?.enterOtp ?? 'Nhập mã xác minh',
          style: AppTypography.textTheme.headlineMedium?.copyWith(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Mã xác minh đã được gửi đến số điện thoại ${_phoneController.text}. Nhập "123456" để tiếp tục.',
          style: const TextStyle(color: AppColors.textSecondary, height: 1.4),
        ),
        const SizedBox(height: 32),
        AppTextField(
          controller: _otpController,
          label: l10n?.enterOtp ?? 'Mã xác minh (OTP)',
          hintText: '123456',
          keyboardType: TextInputType.number,
          validator: (val) => AppValidators.otp(val, context: context),
        ),
      ],
    );
  }

  Widget _buildResetStep(AppLocalizations? l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n?.resetPassword ?? 'Thiết lập mật khẩu mới',
          style: AppTypography.textTheme.headlineMedium?.copyWith(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n?.newPassword ??
              'Mật khẩu mới của bạn phải khác các mật khẩu đã sử dụng trước đây.',
          style: const TextStyle(color: AppColors.textSecondary, height: 1.4),
        ),
        const SizedBox(height: 32),
        AppTextField(
          controller: _passwordController,
          label: l10n?.newPassword ?? 'Mật khẩu mới',
          hintText: l10n?.passwordHint ?? 'Nhập mật khẩu mới',
          obscureText: _obscurePassword,
          validator: (val) => AppValidators.password(val, context),
          suffixIcon: IconButton(
            icon: Icon(
              _obscurePassword
                  ? Icons.visibility_off_rounded
                  : Icons.visibility_rounded,
              color: AppColors.textSecondary,
            ),
            onPressed: () =>
                setState(() => _obscurePassword = !_obscurePassword),
          ),
        ),
        const SizedBox(height: 20),
        AppTextField(
          controller: _confirmPasswordController,
          label: l10n?.confirmPassword ?? 'Xác nhận mật khẩu mới',
          hintText: l10n?.confirmPassword ?? 'Nhập lại mật khẩu mới',
          obscureText: _obscureConfirmPassword,
          validator: (val) => AppValidators.confirmPassword(
            val,
            _passwordController.text,
            context,
          ),
          suffixIcon: IconButton(
            icon: Icon(
              _obscureConfirmPassword
                  ? Icons.visibility_off_rounded
                  : Icons.visibility_rounded,
              color: AppColors.textSecondary,
            ),
            onPressed: () => setState(
              () => _obscureConfirmPassword = !_obscureConfirmPassword,
            ),
          ),
        ),
      ],
    );
  }
}
