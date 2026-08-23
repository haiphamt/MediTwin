import 'package:flutter/material.dart';

/// Widget hỗ trợ hiệu ứng Fade-in kết hợp Slide nhẹ nhàng (Staggered Animation)
/// Chuẩn thời lượng: 260–320ms, Curve: Curves.easeOutCubic
class AppFadeSlide extends StatefulWidget {
  final Widget child;
  final int index;
  final Duration duration;
  final double offsetDistance;
  final Axis direction;
  final int delayMs;
  final bool animate;

  const AppFadeSlide({
    super.key,
    required this.child,
    this.index = 0,
    this.duration = const Duration(milliseconds: 280),
    this.offsetDistance = 16.0,
    this.direction = Axis.vertical,
    this.delayMs = 45,
    this.animate = true,
  });

  @override
  State<AppFadeSlide> createState() => _AppFadeSlideState();
}

class _AppFadeSlideState extends State<AppFadeSlide>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ),
    );

    final offsetBegin = widget.direction == Axis.vertical
        ? Offset(0.0, widget.offsetDistance / 100)
        : Offset(widget.offsetDistance / 100, 0.0);

    _slideAnimation = Tween<Offset>(
      begin: offsetBegin,
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ),
    );

    if (widget.animate) {
      final totalDelay = widget.index * widget.delayMs;
      if (totalDelay > 0) {
        Future.delayed(Duration(milliseconds: totalDelay), () {
          if (mounted) _controller.forward();
        });
      } else {
        _controller.forward();
      }
    } else {
      _controller.value = 1.0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: widget.child,
      ),
    );
  }
}
