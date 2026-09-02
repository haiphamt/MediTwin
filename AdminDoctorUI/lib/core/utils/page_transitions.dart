import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Helper tạo page transition chuẩn cho mọi route dạng push (vào màn hình con).
/// Kiểu: slide-from-right + fade nhẹ, 280ms — chuẩn iOS/Android.
CustomTransitionPage<T> buildSlideTransitionPage<T>({
  required BuildContext context,
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<T>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 280),
    reverseTransitionDuration: const Duration(milliseconds: 240),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      // Slide-from-right
      final slideAnimation =
          Tween<Offset>(
            begin: const Offset(1.0, 0.0),
            end: Offset.zero,
          ).animate(
            CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            ),
          );

      // Fade nhẹ kèm theo
      final fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: animation,
          curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
        ),
      );

      // Màn hình cũ hơi slide sang trái khi trang mới đẩy vào
      final secondarySlide =
          Tween<Offset>(
            begin: Offset.zero,
            end: const Offset(-0.3, 0.0),
          ).animate(
            CurvedAnimation(
              parent: secondaryAnimation,
              curve: Curves.easeOutCubic,
            ),
          );

      return SlideTransition(
        position: secondarySlide,
        child: FadeTransition(
          opacity: fadeAnimation,
          child: SlideTransition(position: slideAnimation, child: child),
        ),
      );
    },
  );
}
