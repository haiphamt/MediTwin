import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/colors.dart';
import '../../../../app/theme/typography.dart';
import '../providers/onboarding_provider.dart';
import '../widgets/tilted_feature_card.dart';

class OnboardingFeaturesScreen extends ConsumerWidget {
  const OnboardingFeaturesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: const Color(0xFF003875), // Màu xanh nước biển y tế
      body: Stack(
        children: [
          // Background organic curves/faint waves
          CustomPaint(
            size: Size.infinite,
            painter: BackgroundWavePainter(),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  const SizedBox(height: 12),

                  // Top indicator or back button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: () => context.pop(),
                        icon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 20),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          ref.read(onboardingProvider.notifier).completeOnboarding();
                          context.go('/login');
                        },
                        child: Text(
                          'Bỏ qua',
                          style: TextStyle(
                            fontFamily: AppTypography.fontFamily,
                            color: const Color(0xFFD8E2FF),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const Spacer(flex: 2),

                  // Card 1: Theo dõi & Thấu hiểu bệnh nhân (Soft Pink)
                  const TiltedFeatureCard(
                    rotationDegrees: -3.5,
                    backgroundColor: Color(0xFFFEDEE1),
                    title: 'Thấu hiểu & Theo dõi Bệnh nhân',
                    description:
                        'Nắm bắt toàn diện các chỉ số sức khỏe, diễn biến triệu chứng và hồ sơ bệnh án theo thời gian thực để hỗ trợ bệnh nhân kịp thời.',
                    badgeBackgroundColor: Color(0xFFFFD4D8),
                    badgePosition: BadgePosition.topRight,
                    badgeIcon: Text('🌻', style: TextStyle(fontSize: 22)),
                  ),

                  const SizedBox(height: 24),

                  // Card 2: Không gian trao đổi an toàn (Soft Lilac)
                  const TiltedFeatureCard(
                    rotationDegrees: 2.2,
                    backgroundColor: Color(0xFFE4DCFA),
                    title: 'Không gian Trao đổi An toàn & Bảo mật',
                    description:
                        'Tư vấn trực tiếp và tham gia giải đáp y khoa trên diễn đàn. Mọi thông tin trao đổi đều được bảo mật tối đa theo quy chuẩn y tế.',
                    badgeBackgroundColor: Color(0xFFD6C8F8),
                    badgePosition: BadgePosition.topLeft,
                    badgeIcon: Text('🧠', style: TextStyle(fontSize: 22)),
                  ),

                  const SizedBox(height: 24),

                  // Card 3: Trợ lý AI hỗ trợ 24/7 (Soft Pastel Yellow)
                  const TiltedFeatureCard(
                    rotationDegrees: -2.0,
                    backgroundColor: Color(0xFFFEF6A6),
                    title: 'Trợ lý AI Đồng hành — Luôn sẵn sàng 24/7',
                    description:
                        'Công nghệ AI phân tích dữ liệu sơ bộ, cảnh báo sớm các bất thường và hỗ trợ bác sĩ đưa ra phác đồ tư vấn chính xác, tối ưu thời gian.',
                    badgeBackgroundColor: Color(0xFFFDEE7A),
                    badgePosition: BadgePosition.topRight,
                    badgeIcon: Text('✨', style: TextStyle(fontSize: 22)),
                  ),

                  const Spacer(flex: 3),

                  // Next / Continue Button (White Pill)
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: () {
                        ref.read(onboardingProvider.notifier).completeOnboarding();
                        context.go('/login');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.primary,
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Tiếp tục',
                            style: TextStyle(
                              fontFamily: AppTypography.fontFamily,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.2,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.arrow_forward_rounded, size: 20),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Subtle faint wave lines painter for background
class BackgroundWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.04)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    for (int i = 0; i < 5; i++) {
      final path = Path();
      final offset = i * 20.0;
      path.moveTo(0, size.height * 0.15 + offset);
      path.cubicTo(
        size.width * 0.4, size.height * 0.35 + offset,
        size.width * 0.6, size.height * 0.55 + offset,
        size.width, size.height * 0.75 + offset,
      );
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
