import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../../features/settings/presentation/providers/settings_provider.dart';

class AdminSidebar extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onItemSelected;

  const AdminSidebar({
    super.key,
    required this.currentIndex,
    required this.onItemSelected,
  });

  @override
  State<AdminSidebar> createState() => _AdminSidebarState();
}

class _AdminSidebarState extends State<AdminSidebar>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = false;
  late AnimationController _animController;
  late Animation<double> _widthAnimation;

  final List<Map<String, dynamic>> _menuItems = [
    {
      'title': 'Dashboard',
      'icon': Icons.grid_view_rounded,
    },
    {
      'title': 'Quản lý bác sĩ',
      'icon': Icons.medical_services_outlined,
    },
    {
      'title': 'Kiểm duyệt Forum',
      'icon': Icons.shield_outlined,
    },
    {
      'title': 'Quản lý người dùng',
      'icon': Icons.people_outline_rounded,
    },
    {
      'title': 'Cài đặt',
      'icon': Icons.tune_outlined,
      'subItems': [
        'Chuyên mục forum',
        'Thông báo hệ thống',
      ],
    },
  ];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _widthAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _onHoverEnter(_) {
    setState(() => _isExpanded = true);
    _animController.forward();
  }

  void _onHoverExit(_) {
    setState(() => _isExpanded = false);
    _animController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: _onHoverEnter,
      onExit: _onHoverExit,
      child: AnimatedBuilder(
        animation: _widthAnimation,
        builder: (context, child) {
          final w = AppSpacing.sidebarWidth +
              (AppSpacing.sidebarWidthExpanded - AppSpacing.sidebarWidth) *
                  _widthAnimation.value;
          return Container(
            width: w,
            margin: const EdgeInsets.only(
              left: AppSpacing.lg,
              top: AppSpacing.lg,
              bottom: AppSpacing.lg,
            ),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSpacing.radiusXXL),
              border: Border.all(color: AppColors.outlineVariant),
              boxShadow: [
                BoxShadow(
                  color: AppColors.onBackground.withValues(alpha: 0.04),
                  blurRadius: 20,
                  offset: const Offset(4, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                const SizedBox(height: AppSpacing.xxl),
                // ── Logo ──────────────────────────────────────────────
                _buildLogo(),
                const SizedBox(height: AppSpacing.x3l),

                // ── Section label ─────────────────────────────────────
                if (_isExpanded) _buildSectionLabel('ĐIỀU HƯỚNG'),
                const SizedBox(height: AppSpacing.sm),

                // ── Nav Items ─────────────────────────────────────────
                Expanded(
                  child: ListView.builder(
                    padding: EdgeInsets.symmetric(
                      horizontal:
                          _isExpanded ? AppSpacing.md : AppSpacing.sm,
                    ),
                    itemCount: _menuItems.length,
                    itemBuilder: (context, index) =>
                        _buildNavItem(context, index),
                  ),
                ),

                const SizedBox(height: AppSpacing.xxl),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildLogo() {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: _isExpanded ? AppSpacing.xl : AppSpacing.xs,
      ),
      child: AnimatedCrossFade(
        duration: const Duration(milliseconds: 180),
        crossFadeState: _isExpanded
            ? CrossFadeState.showSecond
            : CrossFadeState.showFirst,
        firstChild: Center(
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primaryLight, AppColors.primary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(AppSpacing.radiusMD),
            ),
            child: const Icon(
              Icons.local_hospital_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
        ),
        secondChild: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primaryLight, AppColors.primary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(AppSpacing.radiusMD),
              ),
              child: const Icon(
                Icons.local_hospital_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'MediTwin',
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onSurface,
                      letterSpacing: -0.3,
                    ),
                  ),
                  Text(
                    'Admin Portal',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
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
  }

  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.xs,
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
            color: AppColors.outline,
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, int index) {
    final item = _menuItems[index];
    final isSelected = widget.currentIndex == index;
    final hasSubItems = item['subItems'] != null;
    final iconData = item['icon'] as IconData;

    Widget tile = MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => widget.onItemSelected(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          margin: const EdgeInsets.only(bottom: AppSpacing.xs),
          padding: EdgeInsets.symmetric(
            horizontal: _isExpanded ? AppSpacing.md : 0,
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primaryMuted
                : Colors.transparent,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMD),
            border: isSelected
                ? Border.all(
                    color: AppColors.primaryContainer.withValues(alpha: 0.8),
                    width: 1,
                  )
                : null,
          ),
          child: Row(
            mainAxisAlignment: _isExpanded
                ? MainAxisAlignment.start
                : MainAxisAlignment.center,
            children: [
              // Active indicator bar
              if (isSelected && _isExpanded)
                Container(
                  width: 3,
                  height: 18,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                  margin: const EdgeInsets.only(right: AppSpacing.sm),
                ),
              Icon(
                iconData,
                color: isSelected ? AppColors.primary : AppColors.outline,
                size: 20,
              ),
              if (_isExpanded) ...[
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    item['title'] as String,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w500,
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.onSurfaceVariant,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (hasSubItems)
                  Icon(
                    isSelected
                        ? Icons.expand_more_rounded
                        : Icons.chevron_right_rounded,
                    size: 16,
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.outline,
                  ),
              ],
            ],
          ),
        ),
      ),
    );

    if (!_isExpanded) {
      tile = Tooltip(
        message: item['title'] as String,
        waitDuration: const Duration(milliseconds: 300),
        child: tile,
      );
    }

    return Column(
      children: [
        tile,
        // Sub-items
        if (isSelected && hasSubItems && _isExpanded)
          ...List.generate(
            (item['subItems'] as List).length,
            (subIndex) {
              final subItem = (item['subItems'] as List)[subIndex];
              return Consumer(
                builder: (context, ref, child) {
                  final activeSubIndex =
                      ref.watch(settingsSubTabIndexProvider);
                  final mappedSubIndex = subIndex == 0 ? 0 : 2;
                  final isSubSelected = activeSubIndex == mappedSubIndex;
                  return MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: () {
                        ref
                            .read(settingsSubTabIndexProvider.notifier)
                            .state = mappedSubIndex;
                        widget.onItemSelected(index);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 140),
                        margin: const EdgeInsets.only(
                          left: AppSpacing.xxl,
                          right: AppSpacing.xs,
                          bottom: AppSpacing.xs,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm,
                        ),
                        decoration: BoxDecoration(
                          color: isSubSelected
                              ? AppColors.primaryMuted
                              : Colors.transparent,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusSM),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 5,
                              height: 5,
                              decoration: BoxDecoration(
                                color: isSubSelected
                                    ? AppColors.primary
                                    : AppColors.outline,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              subItem as String,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: isSubSelected
                                    ? AppColors.primary
                                    : AppColors.onSurfaceVariant,
                                fontWeight: isSubSelected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
      ],
    );
  }
}
