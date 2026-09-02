import 'package:flutter/material.dart';
import '../../app/theme/colors.dart';

/// Header capsule (dùng cho Dashboard mobile)
class AppHeaderCapsule extends StatelessWidget {
  final Widget child;

  const AppHeaderCapsule({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 60, left: 24, right: 24, bottom: 60),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: child,
    );
  }
}
