import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/colors.dart';
import '../../../../core/widgets/skeleton_widget.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_fade_slide.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/profile_provider.dart';
import '../widgets/profile_menu_item.dart';
import '../widgets/verification_status_badge.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _showLogoutDialog(BuildContext context, WidgetRef ref) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Row(
          children: [
            Icon(Icons.logout_rounded, color: AppColors.error),
            SizedBox(width: 10),
            Text(
              'Đăng xuất',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        content: const Text(
          'Bạn có chắc chắn muốn đăng xuất khỏi ứng dụng MediTwin?',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
        ),
        actionsPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Hủy',
              style: TextStyle(
                color: AppColors.textHint,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 11),
            ),
            child: const Text(
              'Đăng xuất',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (result == true) {
      ref.read(authProvider.notifier).logout();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileState = ref.watch(profileProvider);
    final profile = profileState.profile;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 120),
        child: Stack(
          children: [
            // Blue Header Background that scrolls with the content
            Container(
              width: double.infinity,
              height: 220 + MediaQuery.of(context).padding.top,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(36),
                  bottomRight: Radius.circular(36),
                ),
              ),
            ),

            // Layout Content
            Column(
              children: [
                // Header Title & Actions
                Padding(
                  padding: EdgeInsets.only(
                    top: MediaQuery.of(context).padding.top + 16,
                    bottom: 24,
                    left: 16,
                    right: 16,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Hồ sơ bác sĩ',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: const Icon(
                            Icons.notifications_none_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                          onPressed: () => context.pushNamed('notifications'),
                        ),
                      ),
                    ],
                  ),
                ),

                // Medical Doctor Profile Card
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: AppCard(
                    padding: const EdgeInsets.all(22),
                    borderRadius: 24,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.12),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                    child: SizedBox(
                      width: double.infinity,
                      child: Column(
                        children: [
                          if (profileState.isLoading && profile == null) ...[
                            const SkeletonWidget(
                              width: 84,
                              height: 84,
                              borderRadius: 42,
                            ),
                            const SizedBox(height: 14),
                            const SkeletonWidget(width: 160, height: 20),
                            const SizedBox(height: 8),
                            const SkeletonWidget(width: 120, height: 14),
                          ] else ...[
                            Hero(
                              tag: 'profile_doctor_avatar',
                              child: Container(
                                width: 88,
                                height: 88,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.primary.withValues(
                                      alpha: 0.25,
                                    ),
                                    width: 3.5,
                                  ),
                                  color: AppColors.primary.withValues(
                                    alpha: 0.08,
                                  ),
                                  image: profile?.avatarURL != null
                                      ? DecorationImage(
                                          image: NetworkImage(
                                            profile!.avatarURL!,
                                          ),
                                          fit: BoxFit.cover,
                                        )
                                      : null,
                                ),
                                child: profile?.avatarURL == null
                                    ? const Icon(
                                        Icons.person_rounded,
                                        size: 50,
                                        color: AppColors.primary,
                                      )
                                    : null,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              profile?.fullName ?? 'Bác sĩ MediTwin',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Chuyên khoa: ${profile?.specialty ?? "Nội khoa"}',
                              style: const TextStyle(
                                fontSize: 13.5,
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Số CCHN: ${profile?.licenseNumber ?? "BS-2026-MED"}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textHint,
                              ),
                            ),
                            const SizedBox(height: 14),
                            if (profile != null)
                              VerificationStatusBadge(status: profile.status),
                          ],
                        ], // closes Column children
                      ), // closes Column
                    ), // closes SizedBox
                  ), // closes AppCard
                ), // closes Padding

                const SizedBox(height: 24),

                // Settings & Actions Sections
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      AppFadeSlide(
                        index: 0,
                        delayMs: 40,
                        duration: const Duration(milliseconds: 260),
                        child: AppCard(
                          padding: const EdgeInsets.all(18),
                          borderRadius: 24,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(left: 4, bottom: 10),
                                child: Text(
                                  'Tài khoản & Hồ sơ',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textHint,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                              ProfileMenuItem(
                                icon: Icons.person_outline_rounded,
                                title: 'Thông tin cá nhân',
                                onTap: () => context.push('/profile/personal'),
                              ),
                              const SizedBox(height: 10),
                              ProfileMenuItem(
                                icon: Icons.verified_user_outlined,
                                title: 'Chứng chỉ & Trạng thái xác minh',
                                onTap: () =>
                                    context.push('/profile/certificates'),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      AppFadeSlide(
                        index: 1,
                        delayMs: 40,
                        duration: const Duration(milliseconds: 260),
                        child: AppCard(
                          padding: const EdgeInsets.all(18),
                          borderRadius: 24,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(left: 4, bottom: 10),
                                child: Text(
                                  'Cài đặt ứng dụng',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textHint,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                              ProfileMenuItem(
                                icon: Icons.notifications_none_rounded,
                                title: 'Cài đặt thông báo',
                                onTap: () =>
                                    context.push('/profile/notifications'),
                              ),
                              const SizedBox(height: 10),
                              ProfileMenuItem(
                                icon: Icons.help_outline_rounded,
                                title: 'Hướng dẫn sử dụng Bác sĩ',
                                onTap: () => context.push('/profile/guide'),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Logout pill button
                      AppFadeSlide(
                        index: 2,
                        delayMs: 40,
                        duration: const Duration(milliseconds: 260),
                        child: SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton.icon(
                            onPressed: () => _showLogoutDialog(context, ref),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.error.withValues(
                                alpha: 0.08,
                              ),
                              foregroundColor: AppColors.error,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(26),
                                side: BorderSide(
                                  color: AppColors.error.withValues(alpha: 0.3),
                                ),
                              ),
                            ),
                            icon: const Icon(Icons.logout_rounded, size: 20),
                            label: const Text(
                              'ĐĂNG XUẤT',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.8,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ], // closes children of NEW Column
            ), // closes NEW Column
          ], // closes children of Stack
        ), // closes Stack
      ), // closes SingleChildScrollView
    );
  }
}
