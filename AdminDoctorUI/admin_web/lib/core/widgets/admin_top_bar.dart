import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

class AdminTopBar extends ConsumerWidget implements PreferredSizeWidget {
  final String title;
  final String subtitle;
  final Function(int)? onSelectTab;
  final bool isInverse;

  const AdminTopBar({
    super.key,
    required this.title,
    this.subtitle = 'Hệ thống quản trị',
    this.onSelectTab,
    this.isInverse = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    const weekdays = [
      'Thứ Hai',
      'Thứ Ba',
      'Thứ Tư',
      'Thứ Năm',
      'Thứ Sáu',
      'Thứ Bảy',
      'Chủ Nhật',
    ];
    final weekdayStr = weekdays[now.weekday - 1];
    final dateStr = '$weekdayStr, ${DateFormat('dd/MM/yyyy').format(now)}';

    return Container(
      height: AppSpacing.topBarHeight,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xxl,
        vertical: 0,
      ),
      decoration: const BoxDecoration(color: Colors.transparent),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // ── Page Title & Breadcrumb ──────────────────────────────────
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title.isNotEmpty ? title : 'MediTwin Admin',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: isInverse ? Colors.white : AppColors.onSurface,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'MediTwin',
                    style: TextStyle(
                      fontSize: 12,
                      color: isInverse
                          ? Colors.white.withValues(alpha: 0.6)
                          : AppColors.outline,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 14,
                    color: isInverse
                        ? Colors.white.withValues(alpha: 0.6)
                        : AppColors.outline,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: isInverse
                          ? Colors.white.withValues(alpha: 0.9)
                          : AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),

          const Spacer(),

          // ── Date chip ────────────────────────────────────────────────
          Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            decoration: BoxDecoration(
              color: isInverse
                  ? Colors.white.withValues(alpha: 0.12)
                  : AppColors.surface,
              borderRadius: BorderRadius.circular(AppSpacing.radiusLG),
              border: Border.all(
                color: isInverse
                    ? Colors.white.withValues(alpha: 0.15)
                    : AppColors.outlineVariant,
              ),
              boxShadow: isInverse
                  ? []
                  : [
                      BoxShadow(
                        color: AppColors.onBackground.withValues(alpha: 0.03),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.calendar_today_rounded,
                  size: 14,
                  color: isInverse ? Colors.white : AppColors.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  dateStr,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: isInverse
                        ? Colors.white.withValues(alpha: 0.9)
                        : AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),

          // ── Notification bell ────────────────────────────────────────
          NotificationButton(isInverse: isInverse, onSelectTab: onSelectTab),
          const SizedBox(width: AppSpacing.md),

          // ── Profile chip with Dropdown ───────────────────────────────
          ProfileChip(isInverse: isInverse, onSelectTab: onSelectTab),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(AppSpacing.topBarHeight);
}

// ─────────────────────────────────────────────────────────────────────────────
// Notification Button & Dropdown
// ─────────────────────────────────────────────────────────────────────────────

class NotificationButton extends StatefulWidget {
  final Function(int)? onSelectTab;
  final bool isInverse;
  const NotificationButton({
    super.key,
    this.onSelectTab,
    this.isInverse = false,
  });

  @override
  State<NotificationButton> createState() => _NotificationButtonState();
}

class _NotificationButtonState extends State<NotificationButton> {
  bool _isOpen = false;
  bool _showAll = false;
  final OverlayPortalController _overlayCtrl = OverlayPortalController();
  final GlobalKey _buttonKey = GlobalKey();

  void _toggle() {
    setState(() {
      _isOpen = !_isOpen;
      if (_isOpen) {
        _overlayCtrl.show();
      } else {
        _overlayCtrl.hide();
      }
    });
  }

  void _close() {
    if (_isOpen) {
      setState(() {
        _isOpen = false;
        _showAll = false;
        _overlayCtrl.hide();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return OverlayPortal(
      controller: _overlayCtrl,
      overlayChildBuilder: (context) {
        final box = _buttonKey.currentContext?.findRenderObject() as RenderBox?;
        final offset = box?.localToGlobal(Offset.zero) ?? Offset.zero;
        final size = box?.size ?? Size.zero;
        final screenWidth = MediaQuery.of(context).size.width;
        final rightEdge = screenWidth - offset.dx - size.width;

        final initialNotifications = [
          {
            'icon': Icons.medical_services_rounded,
            'iconBg': AppColors.primaryMuted,
            'iconColor': AppColors.primary,
            'title': 'BS. Nguyễn Văn A nộp hồ sơ',
            'subtitle': 'Chuyên khoa Tim mạch · 5 phút trước',
            'isNew': true,
          },
          {
            'icon': Icons.flag_rounded,
            'iconBg': AppColors.errorContainer,
            'iconColor': AppColors.error,
            'title': 'Báo cáo vi phạm Forum mới',
            'subtitle': 'Bài viết spam quảng cáo · 20 phút trước',
            'isNew': true,
          },
          {
            'icon': Icons.person_add_rounded,
            'iconBg': AppColors.successContainer,
            'iconColor': AppColors.success,
            'title': 'Người dùng mới đăng ký',
            'subtitle': 'nguyenthib@gmail.com · 1 giờ trước',
            'isNew': false,
          },
        ];

        final extraNotifications = [
          {
            'icon': Icons.system_update_alt_rounded,
            'iconBg': AppColors.primaryMuted,
            'iconColor': AppColors.primary,
            'title': 'Cập nhật hệ thống thành công',
            'subtitle': 'Phiên bản v1.2.0 · 3 giờ trước',
            'isNew': false,
          },
          {
            'icon': Icons.edit_note_rounded,
            'iconBg': AppColors.warningContainer,
            'iconColor': AppColors.warning,
            'title': 'BS. Trần Quốc B chỉnh sửa thông tin',
            'subtitle': 'Chuyên khoa Da liễu · 5 giờ trước',
            'isNew': false,
          },
          {
            'icon': Icons.bug_report_rounded,
            'iconBg': AppColors.errorContainer,
            'iconColor': AppColors.error,
            'title': 'Báo cáo lỗi từ người dùng',
            'subtitle': 'Lỗi đăng nhập mobile · 1 ngày trước',
            'isNew': false,
          },
        ];

        final currentList = _showAll
            ? [...initialNotifications, ...extraNotifications]
            : initialNotifications;

        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                onTap: _close,
                behavior: HitTestBehavior.translucent,
                child: const SizedBox.expand(),
              ),
            ),
            Positioned(
              top: offset.dy + size.height + 8,
              right: rightEdge,
              child: Material(
                elevation: 20,
                shadowColor: Colors.black.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(AppSpacing.radiusXL),
                color: AppColors.surface,
                child: Container(
                  width: 360,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusXL),
                    border: Border.all(color: AppColors.outlineVariant),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xl,
                          vertical: AppSpacing.lg,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Thông báo hệ thống',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                                color: AppColors.onSurface,
                              ),
                            ),
                            _UnreadBadge(
                              '${initialNotifications.where((n) => n['isNew'] as bool).length} mới',
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1, color: AppColors.outlineVariant),

                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: _showAll ? 320 : 240,
                        ),
                        child: Scrollbar(
                          thumbVisibility: true,
                          child: ListView.separated(
                            shrinkWrap: true,
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.sm,
                            ),
                            itemCount: currentList.length,
                            separatorBuilder: (context, index) => const Divider(
                              height: 1,
                              color: AppColors.outlineVariant,
                            ),
                            itemBuilder: (context, index) {
                              final item = currentList[index];
                              return InkWell(
                                onTap: _close,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.xl,
                                    vertical: AppSpacing.md,
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 36,
                                        height: 36,
                                        decoration: BoxDecoration(
                                          color: item['iconBg'] as Color,
                                          borderRadius: BorderRadius.circular(
                                            AppSpacing.radiusSM,
                                          ),
                                        ),
                                        child: Icon(
                                          item['icon'] as IconData,
                                          color: item['iconColor'] as Color,
                                          size: 18,
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.md),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    item['title'] as String,
                                                    style: TextStyle(
                                                      fontWeight:
                                                          item['isNew'] as bool
                                                          ? FontWeight.w600
                                                          : FontWeight.w400,
                                                      fontSize: 13,
                                                      color:
                                                          AppColors.onSurface,
                                                    ),
                                                  ),
                                                ),
                                                if (item['isNew'] as bool) ...[
                                                  const SizedBox(width: 4),
                                                  Container(
                                                    width: 7,
                                                    height: 7,
                                                    decoration:
                                                        const BoxDecoration(
                                                          color:
                                                              AppColors.primary,
                                                          shape:
                                                              BoxShape.circle,
                                                        ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              item['subtitle'] as String,
                                              style: const TextStyle(
                                                fontSize: 11,
                                                color: AppColors.outline,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      const Divider(height: 1, color: AppColors.outlineVariant),

                      if (!_showAll)
                        InkWell(
                          onTap: () {
                            setState(() {
                              _showAll = true;
                            });
                          },
                          borderRadius: const BorderRadius.vertical(
                            bottom: Radius.circular(AppSpacing.radiusXL),
                          ),
                          child: Container(
                            height: 48,
                            alignment: Alignment.center,
                            child: const Text(
                              'Xem tất cả thông báo',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        )
                      else
                        const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
      child: MouseRegion(
        key: _buttonKey,
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: _toggle,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: widget.isInverse
                  ? Colors.white.withValues(alpha: 0.12)
                  : AppColors.surface,
              shape: BoxShape.circle,
              border: Border.all(
                color: widget.isInverse
                    ? Colors.white.withValues(alpha: 0.15)
                    : AppColors.outlineVariant,
              ),
              boxShadow: widget.isInverse
                  ? []
                  : [
                      BoxShadow(
                        color: AppColors.onBackground.withValues(alpha: 0.03),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  Icons.notifications_none_rounded,
                  color: widget.isInverse
                      ? Colors.white
                      : AppColors.onSurfaceVariant,
                  size: 20,
                ),
                Positioned(
                  top: 9,
                  right: 9,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.error,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _UnreadBadge extends StatelessWidget {
  final String label;
  const _UnreadBadge(this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.error,
        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Profile Chip with Dropdown
// ─────────────────────────────────────────────────────────────────────────────

class ProfileChip extends StatefulWidget {
  final Function(int)? onSelectTab;
  final bool isInverse;
  const ProfileChip({super.key, this.onSelectTab, this.isInverse = false});

  @override
  State<ProfileChip> createState() => ProfileChipState();
}

class ProfileChipState extends State<ProfileChip> {
  bool _hovered = false;
  bool _isOpen = false;
  final OverlayPortalController _overlayCtrl = OverlayPortalController();
  final GlobalKey _buttonKey = GlobalKey();

  void _toggle() {
    setState(() {
      _isOpen = !_isOpen;
      if (_isOpen) {
        _overlayCtrl.show();
      } else {
        _overlayCtrl.hide();
      }
    });
  }

  void _close() {
    if (_isOpen) {
      setState(() {
        _isOpen = false;
        _overlayCtrl.hide();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return OverlayPortal(
      controller: _overlayCtrl,
      overlayChildBuilder: (context) {
        // Compute position from button key
        final box = _buttonKey.currentContext?.findRenderObject() as RenderBox?;
        final offset = box?.localToGlobal(Offset.zero) ?? Offset.zero;
        final size = box?.size ?? Size.zero;
        final screenWidth = MediaQuery.of(context).size.width;
        final rightEdge = screenWidth - offset.dx - size.width;

        return Stack(
          children: [
            // Invisible full-screen barrier to catch outside taps
            Positioned.fill(
              child: GestureDetector(
                onTap: _close,
                behavior: HitTestBehavior.translucent,
                child: const SizedBox.expand(),
              ),
            ),
            // The actual dropdown menu
            Positioned(
              top: offset.dy + size.height + 8,
              right: rightEdge,
              child: Material(
                elevation: 20,
                shadowColor: Colors.black.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(AppSpacing.radiusXL),
                color: AppColors.surface,
                child: Container(
                  width: 220,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusXL),
                    border: Border.all(color: AppColors.outlineVariant),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // User Header
                      Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    AppColors.primaryLight,
                                    AppColors.primary,
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: const Center(
                                child: Text(
                                  'AD',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Admin MediTwin',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                      color: AppColors.onSurface,
                                    ),
                                  ),
                                  Text(
                                    'admin@meditwin.vn',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      color: AppColors.outline,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1, color: AppColors.outlineVariant),

                      _buildDropdownItem(
                        icon: Icons.person_outline_rounded,
                        label: 'Hồ sơ cá nhân',
                        iconColor: AppColors.primary,
                        bgColor: AppColors.primaryMuted,
                        onTap: () {
                          _close();
                          widget.onSelectTab?.call(5);
                        },
                      ),

                      _buildDropdownItem(
                        icon: Icons.logout_rounded,
                        label: 'Đăng xuất',
                        iconColor: AppColors.error,
                        bgColor: AppColors.errorContainer,
                        onTap: () {
                          _close();
                          // TODO: hook to auth provider logout()
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
      child: MouseRegion(
        key: _buttonKey,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: _toggle,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            height: 40,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 2,
            ),
            decoration: BoxDecoration(
              color: widget.isInverse
                  ? (_hovered
                        ? Colors.white.withValues(alpha: 0.22)
                        : Colors.white.withValues(alpha: 0.12))
                  : (_hovered ? AppColors.surfaceContainer : AppColors.surface),
              borderRadius: BorderRadius.circular(AppSpacing.radiusLG),
              border: Border.all(
                color: widget.isInverse
                    ? (_hovered
                          ? Colors.white.withValues(alpha: 0.35)
                          : Colors.white.withValues(alpha: 0.15))
                    : (_hovered
                          ? AppColors.primary.withValues(alpha: 0.3)
                          : AppColors.outlineVariant),
              ),
              boxShadow: widget.isInverse
                  ? []
                  : [
                      BoxShadow(
                        color: AppColors.onBackground.withValues(alpha: 0.03),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppColors.primaryLight, AppColors.primary],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Text(
                          'AD',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: widget.isInverse
                              ? const Color(0xFF1E293B)
                              : Colors.white,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: AppSpacing.sm),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Admin MediTwin',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: widget.isInverse
                            ? Colors.white
                            : AppColors.onSurface,
                      ),
                    ),
                    Text(
                      'Super Admin',
                      style: TextStyle(
                        fontSize: 10,
                        color: widget.isInverse
                            ? Colors.white.withValues(alpha: 0.7)
                            : AppColors.outline,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: AppSpacing.xs),
                Icon(
                  _isOpen
                      ? Icons.expand_less_rounded
                      : Icons.expand_more_rounded,
                  size: 16,
                  color: widget.isInverse
                      ? Colors.white.withValues(alpha: 0.8)
                      : AppColors.outline,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDropdownItem({
    required IconData icon,
    required String label,
    required Color iconColor,
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    return _HoverItem(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(AppSpacing.radiusSM),
              ),
              child: Icon(icon, color: iconColor, size: 18),
            ),
            const SizedBox(width: AppSpacing.md),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: iconColor == AppColors.error
                    ? AppColors.error
                    : AppColors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HoverItem extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  const _HoverItem({required this.child, required this.onTap});

  @override
  State<_HoverItem> createState() => _HoverItemState();
}

class _HoverItemState extends State<_HoverItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          color: _isHovered ? AppColors.surfaceContainer : Colors.transparent,
          child: widget.child,
        ),
      ),
    );
  }
}
