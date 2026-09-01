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
          CustomPaint(size: Size.infinite, painter: BackgroundWavePainter()),

          SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverFillRemaining(
                  hasScrollBody: false,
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
                                child: const Icon(
                                  Icons.arrow_back_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                ref
                                    .read(onboardingProvider.notifier)
                                    .completeOnboarding();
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
                        // Card 1: Thu thập & Số hóa (Soft Pink)
                        const TiltedFeatureCard(
                          rotationDegrees: -3.5,
                          backgroundColor: Color(0xFFFEDEE1),
                          title: 'Thu thập & Chuẩn hóa Dữ liệu',
                          description:
                              'Quét và trích xuất tự động thông tin đơn thuốc, lưu trữ tập trung kết quả xét nghiệm. Dữ liệu chuẩn hóa giúp theo dõi toàn diện sức khỏe bệnh nhân.',
                          badgeBackgroundColor: Color(0xFFFFD4D8),
                          badgePosition: BadgePosition.topRight,
                          badgeIcon: Text('📊', style: TextStyle(fontSize: 22)),
                        ),

                        const SizedBox(height: 24),

                        // Card 2: Nền tảng Cộng đồng (Soft Lilac)
                        const TiltedFeatureCard(
                          rotationDegrees: 2.2,
                          backgroundColor: Color(0xFFE4DCFA),
                          title: 'Nền tảng Cộng đồng & Hỏi đáp',
                          description:
                              'Kết nối trực tiếp người dùng với bác sĩ. Tạo môi trường trao đổi kiến thức, tư vấn và chia sẻ kinh nghiệm y tế từ các nguồn đáng tin cậy.',
                          badgeBackgroundColor: Color(0xFFD6C8F8),
                          badgePosition: BadgePosition.topLeft,
                          badgeIcon: Text('💬', style: TextStyle(fontSize: 22)),
                        ),

                        const SizedBox(height: 24),

                        // Card 3: Trợ lý AI (Soft Pastel Yellow)
                        const TiltedFeatureCard(
                          rotationDegrees: -2.0,
                          backgroundColor: Color(0xFFFEF6A6),
                          title: 'Trợ lý AI Hỗ trợ Tư vấn',
                          description:
                              'Tích hợp AI giải đáp câu hỏi thường gặp, giải thích kết quả xét nghiệm cơ bản, làm công cụ đắc lực hỗ trợ bác sĩ tư vấn chủ động và hiệu quả.',
                          badgeBackgroundColor: Color(0xFFFDEE7A),
                          badgePosition: BadgePosition.topRight,
                          badgeIcon: Text('🤖', style: TextStyle(fontSize: 22)),
                        ),

                        const Spacer(flex: 3),

                        // Next / Continue Button (White Pill)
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
                                const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 20,
                                ),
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
        size.width * 0.4,
        size.height * 0.35 + offset,
        size.width * 0.6,
        size.height * 0.55 + offset,
        size.width,
        size.height * 0.75 + offset,
      );
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
