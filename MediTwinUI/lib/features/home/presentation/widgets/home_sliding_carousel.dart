import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import 'mood_tracker_section.dart';
import 'medication_frequency_chart_section.dart';

class HomeSlidingCarousel extends StatefulWidget {
  const HomeSlidingCarousel({super.key});

  @override
  State<HomeSlidingCarousel> createState() => _HomeSlidingCarouselState();
}

class _HomeSlidingCarouselState extends State<HomeSlidingCarousel> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  Timer? _autoTimer;
  bool _isUserInteracting = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _autoTimer?.cancel();
    _autoTimer = Timer.periodic(const Duration(seconds: 6), (timer) {
      if (!_isUserInteracting && _pageController.hasClients) {
        final nextPage = (_currentPage + 1) % 2;
        _pageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 650),
          curve: Curves.easeInOutCubic,
        );
      }
    });
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) {
        _isUserInteracting = true;
      },
      onPointerUp: (_) {
        _isUserInteracting = false;
        _startTimer();
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height:
                168 +
                64 *
                    (MediaQuery.textScalerOf(context).scale(1) - 1).clamp(0, 2),
            child: PageView(
              controller: _pageController,
              onPageChanged: (page) {
                setState(() {
                  _currentPage = page;
                });
              },
              children: const [
                MoodTrackerSection(),
                MedicationFrequencyChartSection(),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Pill Indicator Dots
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(2, (index) {
              final isActive = _currentPage == index;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: isActive ? 20 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColors.primary
                      : AppColors.border.withAlpha(180),
                  borderRadius: BorderRadius.circular(10),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
