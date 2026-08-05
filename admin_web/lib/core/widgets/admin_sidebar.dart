import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_colors.dart';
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

class _AdminSidebarState extends State<AdminSidebar> {
  bool _isExpanded = false;

  final List<Map<String, dynamic>> _menuItems = [
    {'title': 'Dashboard', 'icon': Icons.space_dashboard_outlined, 'activeIcon': Icons.space_dashboard},
    {'title': 'Quản lý bác sĩ', 'icon': Icons.medical_services_outlined, 'activeIcon': Icons.medical_services},
    {'title': 'Kiểm duyệt Forum', 'icon': Icons.rate_review_outlined, 'activeIcon': Icons.rate_review},
    {'title': 'Quản lý người dùng', 'icon': Icons.people_alt_outlined, 'activeIcon': Icons.people_alt},
    {
      'title': 'Cài đặt',
      'icon': Icons.settings_outlined,
      'activeIcon': Icons.settings,
      'subItems': [
        'Chuyên mục forum',
        'Hồ sơ cá nhân',
        'Thông báo hệ thống',
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isExpanded = true),
      onExit: (_) => setState(() => _isExpanded = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        width: _isExpanded ? 240 : 80,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            right: BorderSide(
              color: AppColors.outlineVariant.withValues(alpha: 0.35),
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 16,
              offset: const Offset(4, 0),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            // Header / Brand Logo
            Padding(
              padding: EdgeInsets.symmetric(horizontal: _isExpanded ? 14.0 : 10.0),
              child: Row(
                children: [
                  Container(
                    width: _isExpanded ? 44 : 40,
                    height: _isExpanded ? 44 : 40,
                    decoration: BoxDecoration(
                      color: AppColors.primaryContainer.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.local_hospital_rounded,
                      color: AppColors.primary,
                      size: 26,
                    ),
                  ),
                  if (_isExpanded) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'MediTwin',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                              letterSpacing: 0.2,
                            ),
                          ),
                          Text(
                            'Healthcare Admin',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: AppColors.onSurfaceVariant.withValues(alpha: 0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 28),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0),
              child: Divider(height: 1),
            ),
            const SizedBox(height: 16),
            // Navigation Menu List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                itemCount: _menuItems.length,
                itemBuilder: (context, index) {
                  final item = _menuItems[index];
                  final isSelected = widget.currentIndex == index;
                  final hasSubItems = item['subItems'] != null;

                  Widget menuItemTile = InkWell(
                    onTap: () => widget.onItemSelected(index),
                    borderRadius: BorderRadius.circular(10),
                    mouseCursor: SystemMouseCursors.click,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: EdgeInsets.symmetric(
                        horizontal: _isExpanded ? 12 : 8,
                        vertical: 11,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary.withValues(alpha: 0.08)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.max,
                        children: [
                          // Selection indicator line
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: isSelected ? 3.5 : 0,
                            height: 20,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          SizedBox(width: isSelected ? 6 : 0),
                          Icon(
                            isSelected
                                ? (item['activeIcon'] as IconData)
                                : (item['icon'] as IconData),
                            color: isSelected ? AppColors.primary : AppColors.onSurfaceVariant,
                            size: 22,
                          ),
                          if (_isExpanded) ...[
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                item['title'] as String,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: isSelected ? AppColors.primary : AppColors.onSurface,
                                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (hasSubItems)
                              Icon(
                                isSelected ? Icons.keyboard_arrow_down_rounded : Icons.keyboard_arrow_right_rounded,
                                size: 18,
                                color: isSelected ? AppColors.primary : AppColors.outline,
                              ),
                          ],
                        ],
                      ),
                    ),
                  );

                  // Add Tooltip when sidebar is collapsed
                  if (!_isExpanded) {
                    menuItemTile = Tooltip(
                      message: item['title'] as String,
                      waitDuration: const Duration(milliseconds: 300),
                      child: menuItemTile,
                    );
                  }

                  return Column(
                    children: [
                      menuItemTile,
                      const SizedBox(height: 4),
                      if (isSelected && hasSubItems && _isExpanded)
                        ...List.generate(
                          (item['subItems'] as List).length,
                          (subIndex) {
                            final subItem = (item['subItems'] as List)[subIndex];
                            return Consumer(
                              builder: (context, ref, child) {
                                final activeSubIndex = ref.watch(settingsSubTabIndexProvider);
                                final isSubSelected = activeSubIndex == subIndex;
                                return InkWell(
                                  onTap: () {
                                    ref.read(settingsSubTabIndexProvider.notifier).state = subIndex;
                                    widget.onItemSelected(index);
                                  },
                                  borderRadius: BorderRadius.circular(8),
                                  mouseCursor: SystemMouseCursors.click,
                                  child: Container(
                                    margin: const EdgeInsets.only(left: 36, right: 4, top: 2, bottom: 2),
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: isSubSelected ? AppColors.primary.withValues(alpha: 0.05) : Colors.transparent,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 5,
                                          height: 5,
                                          decoration: BoxDecoration(
                                            color: isSubSelected ? AppColors.primary : AppColors.outline,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            subItem,
                                            style: TextStyle(
                                              color: isSubSelected ? AppColors.primary : AppColors.onSurfaceVariant,
                                              fontWeight: isSubSelected ? FontWeight.w600 : FontWeight.normal,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
