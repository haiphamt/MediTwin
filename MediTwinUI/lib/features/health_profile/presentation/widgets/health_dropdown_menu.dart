import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';

enum HealthViewType { medicine, lab, vaccine, doctor }

class HealthDropdownMenu extends StatelessWidget {
  final HealthViewType currentView;
  final ValueChanged<HealthViewType> onSelected;

  const HealthDropdownMenu({
    super.key,
    required this.currentView,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return PopupMenuButton<HealthViewType>(
      icon: const Icon(Icons.dashboard_customize_rounded),
      tooltip: l10n?.healthSummary ?? 'Tùy chọn y tế',
      position: PopupMenuPosition.under,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: theme.colorScheme.surface,
      elevation: 3,
      offset: const Offset(0, 8),
      onSelected: onSelected,
      itemBuilder: (BuildContext context) => <PopupMenuEntry<HealthViewType>>[
        PopupMenuItem<HealthViewType>(
          value: HealthViewType.medicine,
          child: Row(
            children: [
              Icon(
                Icons.medication_rounded,
                color: currentView == HealthViewType.medicine
                    ? AppColors.primary
                    : theme.colorScheme.onSurface,
                size: 20,
              ),
              const SizedBox(width: 12),
              Text(
                l10n?.cabinetTitle ?? 'Tủ thuốc & Đơn thuốc',
                style: TextStyle(
                  color: currentView == HealthViewType.medicine
                      ? AppColors.primary
                      : theme.colorScheme.onSurface,
                  fontWeight: currentView == HealthViewType.medicine
                      ? FontWeight.bold
                      : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
        PopupMenuItem<HealthViewType>(
          value: HealthViewType.lab,
          child: Row(
            children: [
              Icon(
                Icons.science_rounded,
                color: currentView == HealthViewType.lab
                    ? AppColors.primary
                    : theme.colorScheme.onSurface,
                size: 20,
              ),
              const SizedBox(width: 12),
              Text(
                l10n?.labResultsTitle ?? 'Kết quả xét nghiệm',
                style: TextStyle(
                  color: currentView == HealthViewType.lab
                      ? AppColors.primary
                      : theme.colorScheme.onSurface,
                  fontWeight: currentView == HealthViewType.lab
                      ? FontWeight.bold
                      : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
        PopupMenuItem<HealthViewType>(
          value: HealthViewType.vaccine,
          child: Row(
            children: [
              Icon(
                Icons.vaccines_rounded,
                color: currentView == HealthViewType.vaccine
                    ? AppColors.primary
                    : theme.colorScheme.onSurface,
                size: 20,
              ),
              const SizedBox(width: 12),
              Text(
                l10n?.vaccinesTitle ?? 'Tiêm chủng',
                style: TextStyle(
                  color: currentView == HealthViewType.vaccine
                      ? AppColors.primary
                      : theme.colorScheme.onSurface,
                  fontWeight: currentView == HealthViewType.vaccine
                      ? FontWeight.bold
                      : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
