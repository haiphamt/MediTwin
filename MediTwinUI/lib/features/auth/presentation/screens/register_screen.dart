import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/notifications/firebase_session_service.dart';

import '../../../../core/shared_widgets/app_text_field.dart';
import '../../../../core/shared_widgets/primary_button.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_validators.dart';
import '../../../../l10n/app_localizations.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isLoading = false;
  bool _useFirebase = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _hasAttemptedSubmit = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _handleRegister() async {
    if (_isLoading) return;
    setState(() {
      _hasAttemptedSubmit = true;
    });

    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      await FirebaseSessionService.register(
        _nameController.text,
        _emailController.text,
        _passwordController.text,
        firebase: _useFirebase,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _useFirebase
                ? 'Đã tạo tài khoản. Mở email để xác minh trước khi đăng nhập.'
                : 'Đã tạo tài khoản. Bạn có thể đăng nhập.',
          ),
        ),
      );
      context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Chưa đăng ký được: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: Text(
          l10n?.registerTitle ?? 'Đăng ký tài khoản',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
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
                Material(
                  type: MaterialType.transparency,
                  child: SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Đăng ký tài khoản Firebase'),
                    value: _useFirebase,
                    onChanged: _isLoading
                        ? null
                        : (value) => setState(() => _useFirebase = value),
                  ),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  enabled: !_isLoading,
                  controller: _nameController,
                  label: '${l10n?.fullName ?? "Họ và tên"} *',
                  hintText: l10n?.fullName ?? 'Nhập họ và tên',
                  autovalidateMode: _hasAttemptedSubmit
                      ? AutovalidateMode.always
                      : AutovalidateMode.onUserInteraction,
                  validator: (val) =>
                      AppValidators.required(val, context: context),
                ),
                const SizedBox(height: 20),
                AppTextField(
                  enabled: !_isLoading,
                  controller: _emailController,
                  label: 'Email *',
                  hintText: 'Nhập địa chỉ email',
                  keyboardType: TextInputType.emailAddress,
                  autovalidateMode: _hasAttemptedSubmit
                      ? AutovalidateMode.always
                      : AutovalidateMode.onUserInteraction,
                  validator: (val) => AppValidators.email(val, context),
                ),
                const SizedBox(height: 20),
                AppTextField(
                  enabled: !_isLoading,
                  controller: _passwordController,
                  label: '${l10n?.password ?? "Mật khẩu"} *',
                  hintText: l10n?.passwordHint ?? 'Nhập mật khẩu',
                  obscureText: _obscurePassword,
                  autovalidateMode: _hasAttemptedSubmit
                      ? AutovalidateMode.always
                      : AutovalidateMode.onUserInteraction,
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
                  enabled: !_isLoading,
                  controller: _confirmPasswordController,
                  label: '${l10n?.confirmPassword ?? "Xác nhận mật khẩu"} *',
                  hintText: l10n?.confirmPassword ?? 'Nhập lại mật khẩu',
                  obscureText: _obscureConfirmPassword,
                  autovalidateMode: _hasAttemptedSubmit
                      ? AutovalidateMode.always
                      : AutovalidateMode.onUserInteraction,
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
                const SizedBox(height: 40),
                PrimaryButton(
                  text: l10n?.registerNow ?? 'Đăng ký',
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
