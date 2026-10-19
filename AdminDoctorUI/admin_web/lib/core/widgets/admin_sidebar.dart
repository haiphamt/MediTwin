import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class AdminSidebar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onItemSelected;
  final bool? expanded;
  const AdminSidebar({
    super.key,
    required this.currentIndex,
    required this.onItemSelected,
    this.expanded,
  });

  @override
  Widget build(BuildContext context) {
    final wide = expanded ?? MediaQuery.sizeOf(context).width >= 1100;
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: NavigationRail(
        extended: wide,
        minWidth: 72,
        minExtendedWidth: 240,
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.primaryContainer,
        selectedIconTheme: const IconThemeData(color: AppColors.primary),
        unselectedIconTheme: const IconThemeData(
          color: AppColors.onSurfaceVariant,
        ),
        selectedLabelTextStyle: const TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelTextStyle: const TextStyle(
          color: AppColors.onSurfaceVariant,
        ),
        selectedIndex: currentIndex,
        onDestinationSelected: onItemSelected,
        leading: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: wide
              ? const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.local_hospital_rounded,
                      color: AppColors.primary,
                      size: 30,
                    ),
                    SizedBox(width: 12),
                    Text(
                      'MediTwin',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                  ],
                )
              : const Icon(
                  Icons.local_hospital_rounded,
                  color: AppColors.primary,
                  size: 30,
                ),
        ),
        destinations: const [
          NavigationRailDestination(
            icon: Tooltip(
              message: 'Tổng quan',
              child: Icon(Icons.grid_view_rounded),
            ),
            label: Text('Tổng quan'),
          ),
          NavigationRailDestination(
            icon: Tooltip(
              message: 'Xác minh bác sĩ',
              child: Icon(Icons.medical_services_outlined),
            ),
            label: Text('Xác minh bác sĩ'),
          ),
          NavigationRailDestination(
            icon: Tooltip(
              message: 'Kiểm duyệt forum',
              child: Icon(Icons.shield_outlined),
            ),
            label: Text('Kiểm duyệt forum'),
          ),
          NavigationRailDestination(
            icon: Tooltip(
              message: 'Chuyên mục forum',
              child: Icon(Icons.category_outlined),
            ),
            label: Text('Chuyên mục forum'),
          ),
        ],
      ),
    );
  }
}
