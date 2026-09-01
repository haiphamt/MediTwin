import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/colors.dart';
import '../../../../app/theme/typography.dart';
import '../providers/onboarding_provider.dart';
import '../widgets/medical_cross_hero.dart';

class OnboardingWelcomeScreen extends ConsumerWidget {
  const OnboardingWelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(
        0xFF003875,
      ), // Màu xanh nước biển y tế đậm (Medical Ocean Blue)
      body: Stack(
        children: [
          // Background subtle organic glow elements
          Positioned(
            top: -60,
            right: -60,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF0070EB).withValues(alpha: 0.35),
              ),
            ),
          ),
          Positioned(
            bottom: 120,
            left: -80,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF00C4DF).withValues(alpha: 0.20),
              ),
            ),
          ),

          SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        const Spacer(flex: 2),

                        // Medical Cross Hero
                        Center(
                          child: MedicalCrossHero(
                            size: size.width * 0.65 > 290
                                ? 290
                                : size.width * 0.65,
                          ),
                        ),

                        const Spacer(flex: 2),

                        // Headline
                        RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            style: TextStyle(
                              fontFamily: AppTypography.fontFamily,
                              fontSize: 28,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                              height: 1.25,
                              letterSpacing: -0.3,
                            ),
                            children: const [
                              TextSpan(text: 'Nền tảng Y tế\n'),
                              TextSpan(
                                text: 'đồng hành & thông minh',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Color(
                                    0xFFA4EEFF,
                                  ), // Tertiary-fixed cyan highlight
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 14),

                        // Subtitle
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            'Theo dõi sức khỏe bệnh nhân, chia sẻ kiến thức chuyên môn và nhận sự hỗ trợ thông minh từ AI — tất cả trong một ứng dụng dành cho Bác sĩ.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: AppTypography.fontFamily,
                              fontSize: 13.5,
                              color: const Color(
                                0xFFD8E2FF,
                              ), // Primary-fixed light blue
                              height: 1.5,
                            ),
                          ),
                        ),

                        const Spacer(flex: 3),

                        // Get Started Button (White Pill)
                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: ElevatedButton(
                            onPressed: () {
                              context.push('/onboarding/features');
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: AppColors.primary,
                              elevation: 4,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(28),
                              ),
                            ),
                            child: Text(
                              'Bắt đầu ngay',
                              style: TextStyle(
                                fontFamily: AppTypography.fontFamily,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Log In Button (Deep Ocean Pill)
                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: ElevatedButton(
                            onPressed: () {
                              ref
                                  .read(onboardingProvider.notifier)
                                  .completeOnboarding();
                              context.go('/login');
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF002855),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(28),
                                side: BorderSide(
                                  color: Colors.white.withValues(alpha: 0.15),
                                  width: 1,
                                ),
                              ),
                            ),
                            child: Text(
                              'Đăng nhập',
                              style: TextStyle(
                                fontFamily: AppTypography.fontFamily,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
