import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../app/theme/typography.dart';

enum BadgePosition { topLeft, topRight }

class TiltedFeatureCard extends StatelessWidget {
  final String title;
  final String description;
  final Color backgroundColor;
  final double rotationDegrees;
  final Widget badgeIcon;
  final Color badgeBackgroundColor;
  final BadgePosition badgePosition;

  const TiltedFeatureCard({
    super.key,
    required this.title,
    required this.description,
    required this.backgroundColor,
    required this.rotationDegrees,
    required this.badgeIcon,
    required this.badgeBackgroundColor,
    this.badgePosition = BadgePosition.topRight,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: rotationDegrees * (math.pi / 180),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Main Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Title
                Padding(
                  padding: EdgeInsets.only(
                    right: badgePosition == BadgePosition.topRight ? 48.0 : 0.0,
                    left: badgePosition == BadgePosition.topLeft ? 48.0 : 0.0,
                  ),
                  child: Text(
                    title,
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamily,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF0B1C30),
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                // Description
                Text(
                  description,
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamily,
                    fontSize: 13,
                    color: const Color(0xFF424753),
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),

          // Corner Badge
          Positioned(
            top: -10,
            left: badgePosition == BadgePosition.topLeft ? 14 : null,
            right: badgePosition == BadgePosition.topRight ? 14 : null,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: badgeBackgroundColor,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Center(child: badgeIcon),
            ),
          ),
        ],
      ),
    );
  }
}
