import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/shared_widgets/app_text_field.dart';
import '../../../../core/shared_widgets/language_switcher.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/app_validators.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/user_provider.dart';
import '../../domain/models/user_model.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final _phoneFocus = FocusNode();
  final _passwordFocus = FocusNode();

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _hasAttemptedSubmit = false;
  bool _rememberMe = true;

  late final AnimationController _animController;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  bool get _isFormValid {
    return AppValidators.phone(_phoneController.text) == null &&
        AppValidators.required(_passwordController.text) == null;
  }

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero)
        .animate(
          CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
        );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _phoneFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _hasAttemptedSubmit = true;
    });

    if (!_formKey.currentState!.validate()) {
      if (AppValidators.phone(_phoneController.text, context) != null) {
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
      _showErrorMessage(
        l10n?.serverConnectionError ??
            'Không thể kết nối đến máy chủ.\nVui lòng kiểm tra kết nối Internet.',
      );
      return;
    }

    if (cleanPhone == '1111111111') {
      setState(() => _isLoading = false);
      _showErrorMessage(
        l10n?.accountLockedError ??
            'Tài khoản của bạn đã bị khóa.\nVui lòng liên hệ bộ phận hỗ trợ.',
      );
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
      (acc) =>
          acc['phone'] == cleanPhone &&
          acc['password'] == _passwordController.text,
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
      _showErrorMessage(
        l10n?.invalidCredentialsError ??
            'Số điện thoại hoặc mật khẩu không chính xác.',
      );
    }
  }

  void _showErrorMessage(String message) {
    final l10n = AppLocalizations.of(context);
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
          label: l10n?.close ?? 'Đóng',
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
    final l10n = AppLocalizations.of(context);
    final topPadding = MediaQuery.of(context).padding.top;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  children: [
                    // ── Gradient Header ──────────────────────────────────────────
                    Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF4A7EF7), Color(0xFF5B8DEF)],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(36),
                          bottomRight: Radius.circular(36),
                        ),
                      ),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          // Decorative soft circles
                          Positioned(
                            top: -20,
                            right: -30,
                            child: Container(
                              width: 160,
                              height: 160,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withValues(alpha: 0.08),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 30,
                            left: -50,
                            child: Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withValues(alpha: 0.06),
                              ),
                            ),
                          ),
                          // Language Switcher - top left
                          Positioned(
                            top: topPadding + 12,
                            left: 16,
                            child: const LanguageSwitcher(),
                          ),
                          // Help button - top right
                          Positioned(
                            top: topPadding + 12,
                            right: 16,
                            child: TextButton.icon(
                              onPressed: _showHelpDialog,
                              icon: const Icon(
                                Icons.help_outline_rounded,
                                size: 16,
                                color: Colors.white,
                              ),
                              label: Text(
                                l10n?.helpBtn ?? 'Trợ giúp',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                              ),
                            ),
                          ),
                          // Logo + Title — centered
                          SizedBox(
                            width: double.infinity,
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(
                                20,
                                topPadding + 80,
                                20,
                                68,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  // Logo circle with white glow
                                  Container(
                                    width: 76,
                                    height: 76,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white.withValues(
                                        alpha: 0.2,
                                      ),
                                      border: Border.all(
                                        color: Colors.white.withValues(
                                          alpha: 0.5,
                                        ),
                                        width: 1.5,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.white.withValues(
                                            alpha: 0.25,
                                          ),
                                          blurRadius: 20,
                                          spreadRadius: 1,
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.health_and_safety_rounded,
                                      size: 36,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    l10n?.loginTitle ?? 'Đăng nhập',
                                    style: AppTypography.textTheme.displayLarge
                                        ?.copyWith(
                                          fontSize: 32,
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: -0.5,
                                        ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    l10n?.loginSubtitleHeader ??
                                        'Chào mừng bạn trở lại với MediTwin',
                                    style: TextStyle(
                                      color: Colors.white.withValues(
                                        alpha: 0.82,
                                      ),
                                      fontSize: 15,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // ── Animated Login Card — overlaps header ────────────────────
                    Transform.translate(
                      offset: const Offset(0, -36),
                      child: FadeTransition(
                        opacity: _fadeAnim,
                        child: SlideTransition(
                          position: _slideAnim,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(
                                      0xFF4A7EF7,
                                    ).withValues(alpha: 0.12),
                                    blurRadius: 28,
                                    offset: const Offset(0, 10),
                                  ),
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.05),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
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
                                      label:
                                          l10n?.phoneNumber ?? 'Số điện thoại',
                                      hintText:
                                          l10n?.phoneHint ??
                                          'Nhập số điện thoại',
                                      keyboardType: TextInputType.phone,
                                      autovalidateMode: _hasAttemptedSubmit
                                          ? AutovalidateMode.always
                                          : AutovalidateMode.onUserInteraction,
                                      validator: (val) =>
                                          AppValidators.phone(val, context),
                                      onChanged: (_) => setState(() {}),
                                      onEditingComplete: () =>
                                          _passwordFocus.requestFocus(),
                                    ),
                                    const SizedBox(height: 20),
                                    // Password input
                                    AppTextField(
                                      enabled: !_isLoading,
                                      controller: _passwordController,
                                      focusNode: _passwordFocus,
                                      label: l10n?.password ?? 'Mật khẩu',
                                      hintText:
                                          l10n?.passwordHint ?? 'Nhập mật khẩu',
                                      obscureText: _obscurePassword,
                                      autovalidateMode: _hasAttemptedSubmit
                                          ? AutovalidateMode.always
                                          : AutovalidateMode.onUserInteraction,
                                      validator: (val) =>
                                          AppValidators.required(
                                            val,
                                            context: context,
                                          ),
                                      onChanged: (_) => setState(() {}),
                                      onEditingComplete: () => _handleLogin(),
                                      suffixIcon: IconButton(
                                        tooltip: _obscurePassword
                                            ? (l10n?.showPassword ??
                                                  'Hiện mật khẩu')
                                            : (l10n?.hidePassword ??
                                                  'Ẩn mật khẩu'),
                                        icon: Icon(
                                          _obscurePassword
                                              ? Icons.visibility_off_rounded
                                              : Icons.visibility_rounded,
                                          color: AppColors.textSecondary,
                                        ),
                                        onPressed: () => setState(
                                          () => _obscurePassword =
                                              !_obscurePassword,
                                        ),
                                      ),
                                    ),

                                    const SizedBox(height: 16),

                                    // Remember & Forgot
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Flexible(
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              SizedBox(
                                                width: 22,
                                                height: 22,
                                                child: Checkbox(
                                                  value: _rememberMe,
                                                  onChanged: (val) => setState(
                                                    () => _rememberMe =
                                                        val ?? false,
                                                  ),
                                                  activeColor:
                                                      AppColors.primary,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          6,
                                                        ),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              Flexible(
                                                child: Text(
                                                  l10n?.rememberMeShort ??
                                                      'Ghi nhớ',
                                                  style: AppTypography
                                                      .textTheme
                                                      .bodyMedium
                                                      ?.copyWith(
                                                        color: AppColors
                                                            .textSecondary,
                                                        fontSize: 13,
                                                      ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Flexible(
                                          child: TextButton(
                                            onPressed: () => context.push(
                                              '/forgot-password',
                                            ),
                                            style: TextButton.styleFrom(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 4,
                                                    vertical: 4,
                                                  ),
                                              minimumSize: Size.zero,
                                              tapTargetSize:
                                                  MaterialTapTargetSize
                                                      .shrinkWrap,
                                            ),
                                            child: Text(
                                              l10n?.forgotPassword ??
                                                  'Quên mật khẩu?',
                                              style: AppTypography
                                                  .textTheme
                                                  .labelLarge
                                                  ?.copyWith(
                                                    color: AppColors.primary,
                                                    fontSize: 13,
                                                  ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 24),

                                    // Gradient CTA
                                    _buildLoginButton(l10n),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // ── Bottom Section (Register + Badges) ───────────────────────
                    Transform.translate(
                      offset: const Offset(0, -20),
                      child: FadeTransition(
                        opacity: _fadeAnim,
                        child: Column(
                          children: [
                            Wrap(
                              alignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  l10n?.dontHaveAccount ?? 'Chưa có tài khoản?',
                                  style: AppTypography.textTheme.bodyMedium,
                                ),
                                TextButton(
                                  onPressed: () => context.push('/register'),
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: Text(
                                    l10n?.registerNow ?? 'Đăng ký ngay',
                                    style: AppTypography.textTheme.labelLarge
                                        ?.copyWith(
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            Wrap(
                              alignment: WrapAlignment.center,
                              spacing: 12,
                              runSpacing: 8,
                              children: [
                                _buildSecurityBadge(
                                  Icons.verified_user_outlined,
                                  l10n?.securityBadgeMedical ?? 'Bảo mật Y tế',
                                ),
                                _buildSecurityBadge(
                                  Icons.lock_outline_rounded,
                                  l10n?.securityBadgeEncryption ??
                                      'Mã hóa 256-bit',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Spacer(),
                    FadeTransition(
                      opacity: _fadeAnim,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 24),
                        child: Text(
                          l10n?.copyrightYear ?? '© 2026 MediTwin Vietnam',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLoginButton(AppLocalizations? l10n) {
    final isEnabled = _isFormValid && !_isLoading;
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        decoration: BoxDecoration(
          gradient: isEnabled
              ? const LinearGradient(
                  colors: [Color(0xFF3A72E8), Color(0xFF5B8DEF)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                )
              : LinearGradient(colors: [AppColors.border, AppColors.border]),
          borderRadius: BorderRadius.circular(27),
          boxShadow: isEnabled
              ? [
                  BoxShadow(
                    color: const Color(0xFF3A72E8).withValues(alpha: 0.35),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ]
              : [],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(27),
          child: InkWell(
            borderRadius: BorderRadius.circular(27),
            onTap: isEnabled ? _handleLogin : null,
            child: Center(
              child: _isLoading
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 20,
                            color: isEnabled
                                ? Colors.white
                                : AppColors.textSecondary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            l10n?.loginButton ?? 'Đăng nhập',
                            style: TextStyle(
                              color: isEnabled
                                  ? Colors.white
                                  : AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSecurityBadge(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.8)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.primary, size: 15),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 11.5,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  void _showHelpDialog() {
    final l10n = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              const Icon(Icons.help_outline_rounded, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n?.helpAndFaq ?? 'Hỗ trợ & FAQ',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n?.helpFaqQ1 ?? '1. MediTwin là gì?',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n?.helpFaqA1 ??
                      'MediTwin là ứng dụng chăm sóc sức khỏe thông minh giúp bạn quản lý tủ thuốc cá nhân, lịch tiêm chủng, kết quả xét nghiệm và kết nối với bác sĩ chuyên khoa.',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n?.helpFaqQ2 ?? '2. Làm sao để đăng nhập tài khoản?',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n?.helpFaqA2 ??
                      'Nhập số điện thoại hợp lệ (độ dài 10 chữ số) và mật khẩu của bạn để đăng nhập hệ thống.',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n?.helpFaqQ3 ?? '3. Bảo mật thông tin như thế nào?',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n?.helpFaqA3 ??
                      'Thông tin sức khỏe cá nhân của bạn được lưu trữ an toàn. Trợ lý AI và bác sĩ chỉ có thể truy cập khi bạn chủ động cấp quyền.',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                l10n?.close ?? 'Đóng',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
