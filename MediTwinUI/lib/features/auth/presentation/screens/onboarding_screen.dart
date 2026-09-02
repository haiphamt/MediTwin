import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/shared_widgets/primary_button.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    final pages = [
      {
        'icon': Icons.medication_rounded,
        'title': l10n?.cabinetTitle ?? 'Quản lý thuốc dễ dàng',
        'description':
            l10n?.emptyCabinetDesc ??
            'Theo dõi và nhận nhắc nhở uống thuốc đúng giờ mỗi ngày.',
        'color': AppColors.primary,
      },
      {
        'icon': Icons.family_restroom_rounded,
        'title': l10n?.familyTitle ?? 'Chăm sóc gia đình',
        'description':
            l10n?.sharedCabinetTitle ??
            'Chia sẻ hồ sơ y tế và quản lý tủ thuốc chung của cả nhà.',
        'color': AppColors.success,
      },
      {
        'icon': Icons.smart_toy_rounded,
        'title': l10n?.aiTitle ?? 'Trợ lý AI y tế',
        'description':
            l10n?.aiSubtitle ??
            'Hỏi đáp các vấn đề sức khỏe nhanh chóng với trợ lý thông minh.',
        'color': AppColors.warning,
      },
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemCount: pages.length,
                itemBuilder: (context, index) {
                  final page = pages[index];
                  return Padding(
                    padding: const EdgeInsets.all(40.0),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(40),
                            decoration: BoxDecoration(
                              color: (page['color'] as Color).withValues(
                                alpha: 0.1,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              page['icon'] as IconData,
                              size: 100,
                              color: page['color'] as Color,
                            ),
                          ),
                          const SizedBox(height: 48),
                          Text(
                            page['title'] as String,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            page['description'] as String,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              height: 1.5,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      pages.length,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        height: 8,
                        width: _currentPage == index ? 24 : 8,
                        decoration: BoxDecoration(
                          color: _currentPage == index
                              ? theme.colorScheme.primary
                              : theme.colorScheme.primary.withValues(
                                  alpha: 0.2,
                                ),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: PrimaryButton(
                      text: _currentPage == pages.length - 1
                          ? (l10n?.finish ?? 'Bắt đầu ngay')
                          : (l10n?.next ?? 'Tiếp tục'),
                      onPressed: _nextPage,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_currentPage < pages.length - 1)
                    TextButton(
                      onPressed: () => context.go('/login'),
                      child: Text(
                        l10n?.skipDose ?? 'Bỏ qua',
                        style: TextStyle(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  else
                    const SizedBox(height: 48), // Spacer to match height
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
