import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../../core/notifications/notification_service.dart';
import '../../../../core/providers/app_settings_provider.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../health_profile/presentation/providers/health_profile_provider.dart';
import '../../../health_profile/presentation/widgets/vitals_summary_card.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Widget _buildInfoRow(
    BuildContext context,
    IconData icon,
    String title,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(width: 12),
          SizedBox(
            width: 110, // Fixed width to prevent wrapping and shifting
            child: Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider);
    final profileAsync = ref.watch(healthProfileProvider);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n?.profileTitle ?? 'Hồ sơ cá nhân'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_active_outlined),
            tooltip: 'Thông báo và nhắc thuốc',
            onPressed: () => context.push('/notification-settings'),
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: AppColors.error),
            tooltip: l10n?.logout ?? 'Đăng xuất',
            onPressed: () async {
              try {
                await NotificationService.instance.logout();
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('$e')));
                }
                return;
              }
              if (!context.mounted) return;
              ref.read(userProvider.notifier).state = null;
              context.go('/login');
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          children: [
            // Avatar Header
            Center(
              child: Stack(
                children: [
                  GestureDetector(
                    onTap: () => _pickAvatar(context, ref),
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.primary.withAlpha(50),
                          width: 6,
                        ),
                      ),
                      child: CircleAvatar(
                        radius: 48,
                        backgroundColor: AppColors.primary,
                        backgroundImage: (user?.avatarUrl.isNotEmpty ?? false)
                            ? (user!.avatarUrl.startsWith('http') ||
                                      user.avatarUrl.startsWith('blob:') ||
                                      kIsWeb)
                                  ? NetworkImage(user.avatarUrl)
                                  : FileImage(File(user.avatarUrl))
                                        as ImageProvider
                            : null,
                        child: (user?.avatarUrl.isEmpty ?? true)
                            ? const Icon(
                                Icons.person,
                                color: AppColors.onPrimary,
                                size: 56,
                              )
                            : null,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 4,
                    child: GestureDetector(
                      onTap: () => _showEditOptions(context, ref, user),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.textPrimary,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.surface,
                            width: 2,
                          ),
                        ),
                        child: const Icon(
                          Icons.edit_rounded,
                          size: 16,
                          color: AppColors.surface,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              user?.fullName ?? (l10n?.guest ?? 'Người dùng'),
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),

            // Personal Info Frame
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha(15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.primary.withAlpha(30)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n?.basicInfo ?? 'Thông tin cơ bản',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildInfoRow(
                    context,
                    Icons.cake_outlined,
                    l10n?.ageLabel ?? 'Tuổi',
                    '${user?.age ?? 28}',
                  ),
                  _buildInfoRow(
                    context,
                    Icons.person_outline_rounded,
                    l10n?.genderLabel ?? 'Giới tính',
                    user?.gender ?? (l10n?.genderMale ?? 'Nam'),
                  ),
                  _buildInfoRow(
                    context,
                    Icons.phone_outlined,
                    l10n?.phoneNumber ?? 'Số điện thoại',
                    user?.phone ?? '0987 654 321',
                  ),
                  _buildInfoRow(
                    context,
                    Icons.email_outlined,
                    'Email',
                    user?.email ?? 'user@gmail.com',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Vitals
            profileAsync.when(
              data: (profile) => VitalsSummaryCard(profile: profile),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(
                child: Text(l10n?.errorLoadingData ?? 'Lỗi tải dữ liệu'),
              ),
            ),
            const SizedBox(height: 24),

            // Accessibility & Language Settings Card
            _buildSettingsSection(context, ref),
            const SizedBox(height: 24),

            GestureDetector(
              onTap: () => _showChangePasswordDialog(context),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(20),
                ),
                alignment: Alignment.center,
                child: Text(
                  l10n?.changePassword ?? 'Đổi mật khẩu',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAvatar(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: ImageSource.gallery);
      if (picked != null) {
        final current = ref.read(userProvider);
        if (current != null) {
          ref.read(userProvider.notifier).state = current.copyWith(
            avatarUrl: picked.path,
          );
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(l10n?.success ?? 'Đã cập nhật ảnh đại diện!'),
                backgroundColor: AppColors.success,
              ),
            );
          }
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${l10n?.error ?? "Lỗi"}: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _showEditOptions(BuildContext context, WidgetRef ref, dynamic user) {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.photo_camera_outlined,
                    color: AppColors.primary,
                  ),
                  title: Text(l10n?.changeAvatar ?? 'Thay đổi ảnh đại diện'),
                  onTap: () {
                    Navigator.pop(context);
                    _pickAvatar(context, ref);
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.person_outline_rounded,
                    color: AppColors.primary,
                  ),
                  title: Text(
                    l10n?.editProfile ?? 'Chỉnh sửa thông tin cơ bản',
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _showEditProfileDialog(context, ref, user);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showEditProfileDialog(
    BuildContext context,
    WidgetRef ref,
    dynamic user,
  ) {
    final l10n = AppLocalizations.of(context);
    final nameController = TextEditingController(text: user?.fullName ?? '');
    final ageController = TextEditingController(text: '${user?.age ?? ''}');
    final phoneController = TextEditingController(text: user?.phone ?? '');
    final emailController = TextEditingController(text: user?.email ?? '');
    String selectedGender = user?.gender ?? (l10n?.genderMale ?? 'Nam');

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: Theme.of(context).colorScheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              title: Text(
                l10n?.editProfile ?? 'Chỉnh sửa thông tin',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: TextButton.icon(
                        icon: const Icon(
                          Icons.photo_camera_outlined,
                          color: AppColors.primary,
                          size: 18,
                        ),
                        label: Text(
                          l10n?.changeAvatar ?? 'Đổi ảnh đại diện',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                          _pickAvatar(context, ref);
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildDialogTextField(
                      controller: nameController,
                      label: l10n?.fullName ?? 'Họ và tên',
                    ),
                    const SizedBox(height: 16),
                    _buildDialogTextField(
                      controller: ageController,
                      label: l10n?.ageLabel ?? 'Tuổi',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n?.genderLabel ?? 'Giới tính',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children:
                          [
                            l10n?.genderMale ?? 'Nam',
                            l10n?.genderFemale ?? 'Nữ',
                            l10n?.genderOther ?? 'Khác',
                          ].map((gender) {
                            final isSelected = selectedGender == gender;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8.0),
                              child: ChoiceChip(
                                label: Text(gender),
                                selected: isSelected,
                                onSelected: (selected) {
                                  if (selected) {
                                    setState(() {
                                      selectedGender = gender;
                                    });
                                  }
                                },
                                selectedColor: AppColors.primary.withAlpha(40),
                                labelStyle: TextStyle(
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppColors.textSecondary,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  side: BorderSide(
                                    color: isSelected
                                        ? AppColors.primary
                                        : AppColors.border,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                    ),
                    const SizedBox(height: 16),
                    _buildDialogTextField(
                      controller: phoneController,
                      label: l10n?.phoneNumber ?? 'Số điện thoại',
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 16),
                    _buildDialogTextField(
                      controller: emailController,
                      label: 'Email',
                      keyboardType: TextInputType.emailAddress,
                    ),
                  ],
                ),
              ),
              actionsPadding: const EdgeInsets.only(
                left: 20,
                right: 20,
                bottom: 20,
              ),
              actions: [
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.border),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: Text(
                          l10n?.cancel ?? 'Hủy',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          final name = nameController.text.trim();
                          final ageStr = ageController.text.trim();
                          final phone = phoneController.text.trim();
                          final email = emailController.text.trim();

                          if (name.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  l10n?.valRequired ??
                                      'Họ và tên không được để trống',
                                ),
                                backgroundColor: AppColors.error,
                              ),
                            );
                            return;
                          }

                          final age = int.tryParse(ageStr);
                          if (age == null || age <= 0 || age > 120) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  l10n?.valPositiveNumberNotNum ??
                                      'Tuổi phải là số nguyên từ 1 đến 120',
                                ),
                                backgroundColor: AppColors.error,
                              ),
                            );
                            return;
                          }

                          final cleanPhone = phone.replaceAll(
                            RegExp(r'\s+'),
                            '',
                          );
                          if (cleanPhone.length != 10) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  l10n?.valPhoneLength ??
                                      'Số điện thoại không hợp lệ',
                                ),
                                backgroundColor: AppColors.error,
                              ),
                            );
                            return;
                          }

                          final updated = (user as UserModel).copyWith(
                            fullName: name,
                            age: age,
                            phone: cleanPhone,
                            email: email,
                            gender: selectedGender,
                          );
                          ref.read(userProvider.notifier).state = updated;
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                l10n?.success ??
                                    'Đã cập nhật thông tin cá nhân!',
                              ),
                              backgroundColor: AppColors.success,
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: Text(
                          l10n?.save ?? 'Lưu',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildDialogTextField({
    required TextEditingController controller,
    required String label,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        labelStyle: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 14,
        ),
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final oldPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).colorScheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: Text(
            l10n?.changePassword ?? 'Đổi mật khẩu',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildDialogTextField(
                  controller: oldPasswordController,
                  label: l10n?.oldPassword ?? 'Mật khẩu cũ',
                  obscureText: true,
                ),
                const SizedBox(height: 16),
                _buildDialogTextField(
                  controller: newPasswordController,
                  label: l10n?.newPassword ?? 'Mật khẩu mới',
                  obscureText: true,
                ),
                const SizedBox(height: 16),
                _buildDialogTextField(
                  controller: confirmPasswordController,
                  label: l10n?.confirmPassword ?? 'Xác nhận mật khẩu mới',
                  obscureText: true,
                ),
              ],
            ),
          ),
          actionsPadding: const EdgeInsets.only(
            left: 20,
            right: 20,
            bottom: 20,
          ),
          actions: [
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.border),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(
                      l10n?.cancel ?? 'Hủy',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      final old = oldPasswordController.text;
                      final newP = newPasswordController.text;
                      final confirm = confirmPasswordController.text;
                      if (old.isEmpty || newP.isEmpty || confirm.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              l10n?.valRequired ??
                                  'Vui lòng điền đầy đủ các trường',
                            ),
                            backgroundColor: AppColors.error,
                          ),
                        );
                        return;
                      }
                      if (newP != confirm) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              l10n?.valConfirmPasswordMismatch ??
                                  'Mật khẩu mới xác nhận không khớp',
                            ),
                            backgroundColor: AppColors.error,
                          ),
                        );
                        return;
                      }
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            l10n?.success ?? 'Đổi mật khẩu thành công!',
                          ),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(
                      l10n?.save ?? 'Đổi mật khẩu',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildSettingsSection(BuildContext context, WidgetRef ref) {
    final textScale = ref.watch(textScaleProvider);
    final locale = ref.watch(appLocaleProvider);
    final theme = Theme.of(context);
    final isVi = locale.languageCode == 'vi';
    final l10n = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.settings_outlined,
                color: AppColors.primary,
                size: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n?.appSettings ??
                      (isVi ? 'Cài đặt ứng dụng' : 'App Settings'),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 16),

          // Text Size option
          Text(
            l10n?.textSize ?? (isVi ? 'Kích thước chữ' : 'Text Size'),
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: TextScaleOption.values.map((option) {
              final isSelected = textScale == option;
              final label = isVi ? option.labelVi : option.labelEn;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: ChoiceChip(
                    label: Text(label),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        ref.read(textScaleProvider.notifier).setScale(option);
                      }
                    },
                    selectedColor: AppColors.primary.withAlpha(40),
                    labelStyle: TextStyle(
                      fontFamily: 'Manrope',
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textSecondary,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                      fontSize: option == TextScaleOption.small
                          ? 14
                          : (option == TextScaleOption.large ? 17 : 15),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.border,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),

          // Language option
          Text(
            l10n?.language ?? (isVi ? 'Ngôn ngữ' : 'Language'),
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: const Text('Tiếng Việt (VI)'),
                  selected: isVi,
                  onSelected: (selected) {
                    if (selected) {
                      ref
                          .read(appLocaleProvider.notifier)
                          .setLocale(const Locale('vi'));
                    }
                  },
                  selectedColor: AppColors.primary.withAlpha(40),
                  labelStyle: TextStyle(
                    fontFamily: 'Manrope',
                    color: isVi ? AppColors.primary : AppColors.textSecondary,
                    fontWeight: isVi ? FontWeight.bold : FontWeight.normal,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: isVi ? AppColors.primary : AppColors.border,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChoiceChip(
                  label: const Text('English (EN)'),
                  selected: !isVi,
                  onSelected: (selected) {
                    if (selected) {
                      ref
                          .read(appLocaleProvider.notifier)
                          .setLocale(const Locale('en'));
                    }
                  },
                  selectedColor: AppColors.primary.withAlpha(40),
                  labelStyle: TextStyle(
                    fontFamily: 'Manrope',
                    color: !isVi ? AppColors.primary : AppColors.textSecondary,
                    fontWeight: !isVi ? FontWeight.bold : FontWeight.normal,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: !isVi ? AppColors.primary : AppColors.border,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
