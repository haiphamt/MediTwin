import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../../core/providers/app_settings_provider.dart';
import '../../../health_profile/presentation/providers/health_profile_provider.dart';
import '../../../health_profile/presentation/widgets/vitals_summary_card.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Widget _buildInfoRow(
      BuildContext context, IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hồ sơ cá nhân'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: AppColors.error),
            tooltip: 'Đăng xuất',
            onPressed: () {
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
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: AppColors.primary.withAlpha(50), width: 6),
                    ),
                    child: const CircleAvatar(
                      radius: 48,
                      backgroundColor: AppColors.primary,
                      child:
                          Icon(Icons.person, color: AppColors.onPrimary, size: 56),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 4,
                    child: GestureDetector(
                      onTap: () => _showEditProfileDialog(context, ref, user),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.textPrimary,
                          shape: BoxShape.circle,
                          border:
                              Border.all(color: AppColors.surface, width: 2),
                        ),
                        child: const Icon(Icons.edit_rounded,
                            size: 16, color: AppColors.surface),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              user?.name ?? 'Người dùng',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              'Thành viên cao cấp',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 32),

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
                    'Thông tin cơ bản',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(color: AppColors.primary),
                  ),
                  const SizedBox(height: 16),
                  _buildInfoRow(context, Icons.cake_outlined, 'Tuổi',
                      '${user?.age ?? 28}'),
                  _buildInfoRow(context, Icons.person_outline_rounded, 'Giới tính',
                      user?.gender ?? 'Nam'),
                  _buildInfoRow(context, Icons.phone_outlined, 'Số điện thoại',
                      user?.phone ?? '0987 654 321'),
                  _buildInfoRow(context, Icons.email_outlined, 'Email',
                      user?.email ?? 'user@gmail.com'),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Vitals
            profileAsync.when(
              data: (profile) => VitalsSummaryCard(profile: profile),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) =>
                  const Center(child: Text('Lỗi tải dữ liệu')),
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
                child: const Text(
                  'Đổi mật khẩu',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  void _showEditProfileDialog(
      BuildContext context, WidgetRef ref, UserModel? user) {
    if (user == null) return;
    final nameController = TextEditingController(text: user.fullName);
    final ageController = TextEditingController(text: user.age.toString());
    final phoneController = TextEditingController(text: user.phone);
    final emailController = TextEditingController(text: user.email);
    String selectedGender = user.gender;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: Theme.of(context).colorScheme.surface,
              title: const Text('Chỉnh sửa thông tin'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Họ và tên'),
                    ),
                    TextField(
                      controller: ageController,
                      decoration: const InputDecoration(labelText: 'Tuổi'),
                      keyboardType: TextInputType.number,
                    ),
                    DropdownButtonFormField<String>(
                      initialValue: selectedGender,
                      decoration: const InputDecoration(labelText: 'Giới tính'),
                      items: const [
                        DropdownMenuItem(value: 'Nam', child: Text('Nam')),
                        DropdownMenuItem(value: 'Nữ', child: Text('Nữ')),
                        DropdownMenuItem(value: 'Khác', child: Text('Khác')),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            selectedGender = val;
                          });
                        }
                      },
                    ),
                    TextField(
                      controller: phoneController,
                      decoration:
                          const InputDecoration(labelText: 'Số điện thoại'),
                      keyboardType: TextInputType.phone,
                    ),
                    TextField(
                      controller: emailController,
                      decoration: const InputDecoration(labelText: 'Email'),
                      keyboardType: TextInputType.emailAddress,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Hủy'),
                ),
                TextButton(
                  onPressed: () {
                    final updated = user.copyWith(
                      fullName: nameController.text.trim(),
                      age: int.tryParse(ageController.text) ?? user.age,
                      phone: phoneController.text.trim(),
                      email: emailController.text.trim(),
                      gender: selectedGender,
                    );
                    ref.read(userProvider.notifier).state = updated;
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Đã cập nhật thông tin cá nhân!'),
                          backgroundColor: Colors.green),
                    );
                  },
                  child: const Text('Lưu'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showChangePasswordDialog(BuildContext context) {
    final oldPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).colorScheme.surface,
          title: const Text('Đổi mật khẩu'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: oldPasswordController,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Mật khẩu cũ'),
                ),
                TextField(
                  controller: newPasswordController,
                  obscureText: true,
                  decoration:
                      const InputDecoration(labelText: 'Mật khẩu mới'),
                ),
                TextField(
                  controller: confirmPasswordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                      labelText: 'Xác nhận mật khẩu mới'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy'),
            ),
            TextButton(
              onPressed: () {
                final old = oldPasswordController.text;
                final newP = newPasswordController.text;
                final confirm = confirmPasswordController.text;
                if (old.isEmpty || newP.isEmpty || confirm.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Vui lòng điền đầy đủ các trường')),
                  );
                  return;
                }
                if (newP != confirm) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Mật khẩu mới xác nhận không khớp')),
                  );
                  return;
                }
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Đổi mật khẩu thành công!'),
                      backgroundColor: Colors.green),
                );
              },
              child: const Text('Đổi mật khẩu'),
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
              const Icon(Icons.settings_outlined, color: AppColors.primary, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  isVi ? 'Cài đặt ứng dụng' : 'App Settings',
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
            isVi ? 'Kích thước chữ' : 'Text Size',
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
                      color: isSelected ? AppColors.primary : AppColors.textSecondary,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      fontSize: option == TextScaleOption.small ? 12 : (option == TextScaleOption.large ? 15 : 13),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: isSelected ? AppColors.primary : AppColors.border,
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
            isVi ? 'Ngôn ngữ' : 'Language',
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
                  label: const Text('Tiếng Việt'),
                  selected: isVi,
                  onSelected: (selected) {
                    if (selected) {
                      ref.read(appLocaleProvider.notifier).setLocale(const Locale('vi'));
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
                    side: BorderSide(color: isVi ? AppColors.primary : AppColors.border),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChoiceChip(
                  label: const Text('English'),
                  selected: !isVi,
                  onSelected: (selected) {
                    if (selected) {
                      ref.read(appLocaleProvider.notifier).setLocale(const Locale('en'));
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
                    side: BorderSide(color: !isVi ? AppColors.primary : AppColors.border),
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
