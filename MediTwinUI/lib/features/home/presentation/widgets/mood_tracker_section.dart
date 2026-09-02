import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';

class MoodTrackerSection extends StatefulWidget {
  const MoodTrackerSection({super.key});

  @override
  State<MoodTrackerSection> createState() => _MoodTrackerSectionState();
}

class _MoodTrackerSectionState extends State<MoodTrackerSection> {
  int _selectedMoodIndex = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final moods = [
      {'label': l10n?.moodGreat ?? 'Tuyệt vời', 'icon': '🤩'},
      {'label': l10n?.moodGood ?? 'Ổn', 'icon': '🙂'},
      {'label': l10n?.moodOkay ?? 'Bình thường', 'icon': '😐'},
      {'label': l10n?.moodBad ?? 'Mệt mỏi', 'icon': '😔'},
      {'label': l10n?.moodAwful ?? 'Bệnh', 'icon': '🤒'},
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border.withAlpha(150), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n?.moodTitle ?? 'Hôm nay bạn thế nào?',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(color: AppColors.textPrimary),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(moods.length, (index) {
              final isSelected = _selectedMoodIndex == index;
              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedMoodIndex = index;
                    });
                  },
                  child: Column(
                    children: [
                      AspectRatio(
                        aspectRatio: 1.0,
                        child: Container(
                          constraints: const BoxConstraints(
                            maxWidth: 54,
                            maxHeight: 54,
                          ),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.secondary
                                : AppColors.background,
                            shape: BoxShape.circle,
                          ),
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final size = constraints.maxWidth;
                              return Text(
                                moods[index]['icon'] as String,
                                style: TextStyle(
                                  fontSize: size * 0.5 > 28 ? 28 : size * 0.5,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        moods[index]['label'] as String,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: isSelected
                              ? AppColors.textPrimary
                              : AppColors.textSecondary,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
