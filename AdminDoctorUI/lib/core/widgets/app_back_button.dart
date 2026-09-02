import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme/colors.dart';

enum AppBackButtonVariant { light, dark, transparent, whiteCard }

/// Nút Back bo tròn cao cấp đồng bộ theo phong cách thiết kế hiện đại
class AppBackButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final AppBackButtonVariant variant;
  final Color? iconColor;
  final double size;

  const AppBackButton({
    super.key,
    this.onPressed,
    this.variant = AppBackButtonVariant.dark,
    this.iconColor,
    this.size = 40.0,
  });

  @override
  State<AppBackButton> createState() => _AppBackButtonState();
}

class _AppBackButtonState extends State<AppBackButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.90,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails _) => _controller.forward();
  void _handleTapUp(TapUpDetails _) {
    _controller.reverse().then((_) {
      if (widget.onPressed != null) {
        widget.onPressed!();
      } else {
        context.pop();
      }
    });
  }

  void _handleTapCancel() => _controller.reverse();

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color defaultIconColor;
    BoxBorder? border;
    List<BoxShadow>? shadows;

    switch (widget.variant) {
      case AppBackButtonVariant.light:
        // Dùng trên nền xanh Primary / nền tối
        bgColor = Colors.white.withValues(alpha: 0.18);
        defaultIconColor = Colors.white;
        border = Border.all(
          color: Colors.white.withValues(alpha: 0.25),
          width: 1,
        );
        break;
      case AppBackButtonVariant.whiteCard:
        // Nút tròn trắng nổi bật trên nền xám nhẹ
        bgColor = Colors.white;
        defaultIconColor = AppColors.textPrimary;
        border = Border.all(
          color: AppColors.border.withValues(alpha: 0.6),
          width: 1,
        );
        shadows = [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ];
        break;
      case AppBackButtonVariant.transparent:
        bgColor = Colors.transparent;
        defaultIconColor = AppColors.textPrimary;
        break;
      case AppBackButtonVariant.dark:
        // Dùng trên nền sáng (ScaffoldBg)
        bgColor = AppColors.primary.withValues(alpha: 0.08);
        defaultIconColor = AppColors.primary;
        border = Border.all(
          color: AppColors.primary.withValues(alpha: 0.12),
          width: 1,
        );
        break;
    }

    final effectiveIconColor = widget.iconColor ?? defaultIconColor;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTapDown: _handleTapDown,
        onTapUp: _handleTapUp,
        onTapCancel: _handleTapCancel,
        behavior: HitTestBehavior.opaque,
        child: AnimatedBuilder(
          animation: _scaleAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: Container(
                width: widget.size,
                height: widget.size,
                margin: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(14),
                  border: border,
                  boxShadow: shadows,
                ),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.only(
                      left: 4.0,
                    ), // Canh giữa visual cho icon chevron
                    child: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: effectiveIconColor,
                      size: widget.size * 0.44,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
