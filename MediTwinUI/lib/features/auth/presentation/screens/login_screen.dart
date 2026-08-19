import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/shared_widgets/app_text_field.dart';
import '../../../../core/shared_widgets/primary_button.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/app_validators.dart';
import '../providers/user_provider.dart';
import '../../domain/models/user_model.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final _phoneFocus = FocusNode();
  final _passwordFocus = FocusNode();
  
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _hasAttemptedSubmit = false;
  bool _rememberMe = true;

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

    final inputPhone = _phoneController.text.trim();
    final cleanPhone = inputPhone.replaceAll(' ', '');

    // Giả lập lỗi server hoặc sai thông tin (Giữ nguyên các ràng buộc đặc biệt về test connection/block)
    if (cleanPhone == '0000000000') {
      setState(() => _isLoading = false);
      _showErrorMessage('Không thể kết nối đến máy chủ.\nVui lòng kiểm tra kết nối Internet.');
      return;
    }
    
    if (cleanPhone == '1111111111') {
      setState(() => _isLoading = false);
      _showErrorMessage('Tài khoản của bạn đã bị khóa.\nVui lòng liên hệ quản trị viên.');
      return;
    }

    // Mock Database Accounts
    final mockAccounts = [
      {
        'phone': '0987654321',
        'password': 'password123',
        'user': const UserModel(
          id: '1',
          fullName: 'Tiền Lê',
          avatarUrl: '',
          age: 28,
          phone: '0987 654 321',
          email: 'user@gmail.com',
          gender: 'Nam',
        ),
      },
      {
        'phone': '0912345678',
        'password': 'password123',
        'user': const UserModel(
          id: '2',
          fullName: 'Nguyễn Văn A',
          avatarUrl: '',
          age: 35,
          phone: '0912 345 678',
          email: 'nguyenvana@gmail.com',
          gender: 'Nam',
        ),
      },
      {
        'phone': '0988888888',
        'password': 'password123',
        'user': const UserModel(
          id: '3',
          fullName: 'Trần Thị B',
          avatarUrl: '',
          age: 25,
          phone: '0988 888 888',
          email: 'tranthib@gmail.com',
          gender: 'Nữ',
        ),
      },
    ];

    final match = mockAccounts.firstWhere(
      (acc) => acc['phone'] == cleanPhone && acc['password'] == _passwordController.text,
      orElse: () => {},
    );

    if (match.isNotEmpty) {
      ref.read(userProvider.notifier).state = match['user'] as UserModel;
      setState(() {
        _isLoading = false;
      });
      // Xóa các snackbar lỗi cũ trước khi chuyển màn hình
      ScaffoldMessenger.of(context).clearSnackBars();
      context.go('/home');
    } else {
      setState(() {
        _isLoading = false;
      });
      _showErrorMessage('Số điện thoại hoặc mật khẩu không chính xác.');
    }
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
          label: 'Đóng',
          textColor: AppColors.surface,
          onPressed: () {
            if (mounted) {
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
            }
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background, // Slate 50 background to make card pop
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: () => _showHelpDialog(),
            child: Text(
              'Trợ giúp',
              style: AppTypography.textTheme.labelLarge?.copyWith(
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Top Blue Header with Curve (Doctor UI alignment, User style)
            Container(
              width: double.infinity,
              height: 260,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(36),
                  bottomRight: Radius.circular(36),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 32),
                  // Logo container (kept from MediTwinUI)
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.accent,
                      border: Border.all(color: AppColors.primary.withValues(alpha: 0.1), width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.health_and_safety_rounded,
                      size: 36,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Đăng nhập',
                    style: AppTypography.textTheme.displayLarge?.copyWith(
                      fontSize: 26,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Chào mừng bạn trở lại với MediTwin',
                    style: AppTypography.textTheme.bodyLarge?.copyWith(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 13,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            // Login Card overlapping header
            Transform.translate(
              offset: const Offset(0, -32),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.08),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Phone input
                        AppTextField(
                          enabled: !_isLoading,
                          controller: _phoneController,
                          focusNode: _phoneFocus,
                          label: 'Số điện thoại',
                          hintText: 'Nhập số điện thoại',
                          keyboardType: TextInputType.phone,
                          prefixIcon: const Icon(Icons.phone_rounded),
                          autovalidateMode: _hasAttemptedSubmit 
                              ? AutovalidateMode.always 
                              : AutovalidateMode.onUserInteraction,
                          validator: AppValidators.phone,
                          onChanged: (_) => setState(() {}),
                          onEditingComplete: () => _passwordFocus.requestFocus(),
                        ),
                        const SizedBox(height: 20),
                        // Password input
                        AppTextField(
                          enabled: !_isLoading,
                          controller: _passwordController,
                          focusNode: _passwordFocus,
                          label: 'Mật khẩu',
                          hintText: 'Nhập mật khẩu',
                          obscureText: _obscurePassword,
                          prefixIcon: const Icon(Icons.lock_rounded),
                          autovalidateMode: _hasAttemptedSubmit 
                              ? AutovalidateMode.always 
                              : AutovalidateMode.onUserInteraction,
                          validator: (val) => AppValidators.required(val, message: 'Vui lòng nhập mật khẩu.'),
                          onChanged: (_) => setState(() {}),
                          onEditingComplete: () => _handleLogin(),
                          suffixIcon: IconButton(
                            tooltip: _obscurePassword ? 'Hiện mật khẩu' : 'Ẩn mật khẩu',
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
                        
                        // Remember & Forgot
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: Checkbox(
                                    value: _rememberMe,
                                    onChanged: (val) => setState(() => _rememberMe = val ?? false),
                                    activeColor: AppColors.primary,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Ghi nhớ',
                                  style: AppTypography.textTheme.bodyMedium?.copyWith(
                                    color: AppColors.textSecondary,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                            TextButton(
                              onPressed: () => context.push('/forgot-password'),
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: Text(
                                'Quên mật khẩu?',
                                style: AppTypography.textTheme.labelLarge?.copyWith(
                                  color: AppColors.primary,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                        
                        const SizedBox(height: 24),
                        
                        // CTA
                        PrimaryButton(
                          text: 'Đăng nhập',
                          isLoading: _isLoading,
                          icon: Icons.arrow_forward_rounded,
                          onPressed: (_isFormValid && !_isLoading) ? _handleLogin : null,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Bottom Links (Register & Security Badges)
            Transform.translate(
              offset: const Offset(0, -16),
              child: Column(
                children: [
                  // Register Link (Centered)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Chưa có tài khoản?',
                        style: AppTypography.textTheme.bodyMedium,
                      ),
                      TextButton(
                        onPressed: () => context.push('/register'),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          'Đăng ký ngay',
                          style: AppTypography.textTheme.labelLarge?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Security Badges (Centered)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildSecurityBadge(Icons.verified_user_outlined, 'Bảo mật Y tế'),
                      const SizedBox(width: 12),
                      _buildSecurityBadge(Icons.lock_outline_rounded, 'Mã hóa 256-bit'),
                    ],
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    '© 2026 MediTwin Vietnam',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSecurityBadge(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.primary, size: 15),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              fontSize: 11.5,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.help_outline_rounded, color: AppColors.primary),
              SizedBox(width: 8),
              Text('Hỗ trợ & FAQ', style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          content: const SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('1. MediTwin là gì?', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                SizedBox(height: 4),
                Text('MediTwin là ứng dụng chăm sóc sức khỏe thông minh giúp bạn quản lý tủ thuốc cá nhân, lịch tiêm chủng, kết quả xét nghiệm và kết nối với bác sĩ chuyên khoa.', style: TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.4)),
                SizedBox(height: 16),
                Text('2. Làm sao để đăng nhập tài khoản?', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                SizedBox(height: 4),
                Text('Nhập số điện thoại hợp lệ (độ dài 10 chữ số) và mật khẩu của bạn để đăng nhập hệ thống.', style: TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.4)),
                SizedBox(height: 16),
                Text('3. Bảo mật thông tin như thế nào?', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                SizedBox(height: 4),
                Text('Thông tin sức khỏe cá nhân của bạn được lưu trữ an toàn. Trợ lý AI và bác sĩ chỉ có thể truy cập khi bạn chủ động cấp quyền.', style: TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.4)),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Đóng', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
            ),
          ],
        );
      },
    );
  }
}
