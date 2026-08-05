import 'package:flutter/material.dart';

class MedicalCrossHero extends StatelessWidget {
  final double size;

  const MedicalCrossHero({
    super.key,
    this.size = 280,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background soft glow
          Container(
            width: size * 0.9,
            height: size * 0.9,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.25),
                  blurRadius: 30,
                  offset: const Offset(0, 15),
                ),
              ],
            ),
          ),

          // Clipped Medical Cross
          ClipPath(
            clipper: RoundedCrossClipper(
              cornerRadius: size * 0.1,
              thicknessRatio: 0.44,
            ),
            child: Container(
              width: size,
              height: size,
              color: const Color(0xFF002D62),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Doctor Image
                  Image.asset(
                    'assets/images/doctor_hero.png',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Image.network(
                        'https://images.unsplash.com/photo-1594824813589-9a296d926fb3?w=800&auto=format&fit=crop&q=80',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: const Color(0xFF00418F),
                          child: const Icon(
                            Icons.medical_services_rounded,
                            color: Colors.white70,
                            size: 80,
                          ),
                        ),
                      );
                    },
                  ),

                  // Elegant diagonal organic sweep overlay (S-curve) matching reference image
                  CustomPaint(
                    size: Size(size, size),
                    painter: OrganicSweepPainter(
                      color: const Color(0xFF003875),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom Clipper for modern rounded Medical Cross (+)
class RoundedCrossClipper extends CustomClipper<Path> {
  final double cornerRadius;
  final double thicknessRatio;

  RoundedCrossClipper({
    required this.cornerRadius,
    required this.thicknessRatio,
  });

  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    final barW = w * thicknessRatio;
    final barH = h * thicknessRatio;

    final hRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(w / 2, h / 2), width: w, height: barH),
      Radius.circular(cornerRadius),
    );
    final vRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(w / 2, h / 2), width: barW, height: h),
      Radius.circular(cornerRadius),
    );

    final pathH = Path()..addRRect(hRect);
    final pathV = Path()..addRRect(vRect);

    return Path.combine(PathOperation.union, pathH, pathV);
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

/// Organic Swoop painter that cuts across the cross
class OrganicSweepPainter extends CustomPainter {
  final Color color;

  OrganicSweepPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.15)
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(0, size.height * 0.44);
    path.cubicTo(
      size.width * 0.35, size.height * 0.40,
      size.width * 0.45, size.height * 0.65,
      size.width * 0.62, size.height * 0.70,
    );
    path.cubicTo(
      size.width * 0.80, size.height * 0.75,
      size.width * 0.95, size.height * 0.68,
      size.width, size.height * 0.70,
    );
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
