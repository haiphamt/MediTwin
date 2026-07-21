import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/shared_widgets/app_text_field.dart';
import '../../../../core/shared_widgets/primary_button.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/app_validators.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final _phoneFocus = FocusNode();
  final _passwordFocus = FocusNode();
  
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _hasAttemptedSubmit = false;

  bool get _isFormValid {
    return AppValidators.phone(_phoneController.text) == null && 
           AppValidators.required(_passwordController.text) == null;
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    _phoneFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    setState(() {
      _hasAttemptedSubmit = true;
    });
    
    if (!_formKey.currentState!.validate()) {
      if (AppValidators.phone(_phoneController.text) != null) {
        _phoneFocus.requestFocus();
      } else {
        _passwordFocus.requestFocus();
      }
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // Mock network request
    await Future.delayed(const Duration(seconds: 1));

    if (!mounted) return;

    // Giáº£ láº­p lá»—i server hoáº·c sai thÃ´ng tin
    if (_phoneController.text.trim() == '0000000000') {
      setState(() => _isLoading = false);
      _showErrorMessage('KhÃ´ng thá»ƒ káº¿t ná»‘i Ä‘áº¿n mÃ¡y chá»§.\nVui lÃ²ng kiá»ƒm tra káº¿t ná»‘i Internet.');
      return;
    }
    
    if (_phoneController.text.trim() == '1111111111') {
      setState(() => _isLoading = false);
      _showErrorMessage('TÃ i khoáº£n cá»§a báº¡n Ä‘Ã£ bá»‹ khÃ³a.\nVui lÃ²ng liÃªn há»‡ quáº£n trá»‹ viÃªn.');
      return;
    }

    // LuÃ´n thÃ nh cÃ´ng náº¿u khÃ´ng thuá»™c cÃ¡c case trÃªn (cho má»¥c Ä‘Ã­ch test form há»£p lá»‡)
    setState(() {
      _isLoading = false;
    });
    context.go('/home');
  }

  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline_rounded, color: AppColors.surface),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: AppColors.surface),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'ÄÃ³ng',
          textColor: AppColors.surface,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface, // Pure white for clean medical look
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: () {},
            child: Text(
              'Trá»£ giÃºp',
              style: AppTypography.textTheme.labelLarge?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                ),
                child: IntrinsicHeight(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      // Brand Header
                      Center(
                        child: Column(
                          children: [
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.accent,
                                border: Border.all(color: AppColors.primary.withOpacity(0.1), width: 2),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withOpacity(0.05),
                                    blurRadius: 20,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.health_and_safety_rounded,
                                size: 40,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              'ÄÄƒng nháº­p',
                              style: AppTypography.textTheme.displayLarge?.copyWith(
                                fontSize: 32,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'ChÃ o má»«ng báº¡n trá»Ÿ láº¡i vá»›i MediTwin',
                              style: AppTypography.textTheme.bodyLarge?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 48),
                      
                      // Forms
                      AppTextField(
                        controller: _phoneController,
                        focusNode: _phoneFocus,
                        label: 'Sá»‘ Ä‘iá»‡n thoáº¡i',
                        hintText: 'Nháº­p sá»‘ Ä‘iá»‡n thoáº¡i',
                        keyboardType: TextInputType.phone,
                        prefixIcon: const Icon(Icons.phone_rounded),
                        autovalidateMode: _hasAttemptedSubmit 
                            ? AutovalidateMode.always 
                            : AutovalidateMode.onUserInteraction,
                        validator: AppValidators.phone,
                        onChanged: (_) => setState(() {}),
                        onEditingComplete: () => _passwordFocus.requestFocus(),
                      ),
                      const SizedBox(height: 24), // 8dp grid
                      AppTextField(
                        controller: _passwordController,
                        focusNode: _passwordFocus,
                        label: 'Máº­t kháº©u',
                        hintText: 'Nháº­p máº­t kháº©u',
                        obscureText: _obscurePassword,
                        prefixIcon: const Icon(Icons.lock_rounded),
                        autovalidateMode: _hasAttemptedSubmit 
                            ? AutovalidateMode.always 
                            : AutovalidateMode.onUserInteraction,
                        validator: (val) => AppValidators.required(val, message: 'Vui lÃ²ng nháº­p máº­t kháº©u.'),
                        onChanged: (_) => setState(() {}),
                        onEditingComplete: () => _handleLogin(),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                            color: AppColors.textSecondary,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Forgot Password
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {},
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            'QuÃªn máº­t kháº©u?',
                            style: AppTypography.textTheme.labelLarge?.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                      
                      // Spacer to push CTA and bottom links to the end if screen is large
                      const Spacer(),
                      const SizedBox(height: 32),
                      
                      // CTA
                      PrimaryButton(
                        text: 'ÄÄƒng nháº­p',
                        isLoading: _isLoading,
                        onPressed: _isFormValid ? _handleLogin : null,
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Register Link
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'ChÆ°a cÃ³ tÃ i khoáº£n?',
                            style: AppTypography.textTheme.bodyMedium,
                          ),
                          const SizedBox(width: 4),
                          TextButton(
                            onPressed: () {},
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(
                              'ÄÄƒng kÃ½ ngay',
                              style: AppTypography.textTheme.labelLarge?.copyWith(
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ),
          );
          }
        ),
      ),
    );
  }
}
