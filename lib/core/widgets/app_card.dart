import 'package:flutter/material.dart';
import '../../app/theme/colors.dart';

/// Card dùng chung cho toàn bộ app MediTwin - Chuẩn bo tròn mềm mại & Micro-animation
class AppCard extends StatefulWidget {
  final Widget child;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final double borderRadius;
  final Border? border;
  final List<BoxShadow>? boxShadow;

  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.onTap,
    this.backgroundColor,
    this.borderRadius = 24.0,
    this.border,
    this.boxShadow,
  });

  @override
  State<AppCard> createState() => _AppCardState();
}

class _AppCardState extends State<AppCard> {
  bool _isPressed = false;
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final bool isInteractive = widget.onTap != null;

    final defaultShadows = [
      BoxShadow(
        color: Colors.black.withValues(alpha: _isHovered ? 0.06 : 0.03),
        blurRadius: _isHovered ? 24 : 18,
        offset: Offset(0, _isHovered ? 8 : 6),
      ),
      BoxShadow(
        color: AppColors.primary.withValues(alpha: _isHovered ? 0.06 : 0.03),
        blurRadius: _isHovered ? 14 : 10,
        offset: Offset(0, _isHovered ? 3 : 2),
      ),
    ];

    Widget cardWidget = AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      margin: widget.margin,
      decoration: BoxDecoration(
        color: widget.backgroundColor ?? Colors.white,
        borderRadius: BorderRadius.circular(widget.borderRadius),
        border: widget.border ??
            Border.all(
              color: _isHovered
                  ? AppColors.primary.withValues(alpha: 0.25)
                  : AppColors.border.withValues(alpha: 0.6),
              width: 1,
            ),
        boxShadow: widget.boxShadow ?? defaultShadows,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(widget.borderRadius),
        child: InkWell(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          onTap: widget.onTap,
          splashColor: AppColors.primary.withValues(alpha: 0.08),
          highlightColor: AppColors.primary.withValues(alpha: 0.04),
          child: Padding(
            padding: widget.padding ?? const EdgeInsets.all(20),
            child: widget.child,
          ),
        ),
      ),
    );

    if (!isInteractive) {
      return cardWidget;
    }

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() {
        _isHovered = false;
        _isPressed = false;
      }),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        behavior: HitTestBehavior.opaque,
        child: AnimatedScale(
          scale: _isPressed
              ? 0.98
              : (_isHovered ? 1.008 : 1.0),
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOutCubic,
          child: cardWidget,
        ),
      ),
    );
  }
}
