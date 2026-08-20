import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class MoodTrackerSection extends StatefulWidget {
  const MoodTrackerSection({super.key});

  @override
  State<MoodTrackerSection> createState() => _MoodTrackerSectionState();
}

class _MoodTrackerSectionState extends State<MoodTrackerSection> {
  int _selectedMoodIndex = 0;

  final List<Map<String, dynamic>> _moods = [
    {'label': 'Tuyệt vời', 'icon': '🤩'},
    {'label': 'Ổn', 'icon': '🙂'},
    {'label': 'Bình thường', 'icon': '😐'},
    {'label': 'Mệt mỏi', 'icon': '😔'},
    {'label': 'Bệnh', 'icon': '🤒'},
  ];

  @override
  Widget build(BuildContext context) {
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
            'Hôm nay bạn thế nào?',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(_moods.length, (index) {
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
                          constraints: const BoxConstraints(maxWidth: 54, maxHeight: 54),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.secondary : AppColors.background,
                            shape: BoxShape.circle,
                          ),
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final size = constraints.maxWidth;
                              return Text(
                                _moods[index]['icon'],
                                style: TextStyle(fontSize: size * 0.5 > 28 ? 28 : size * 0.5),
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _moods[index]['label'],
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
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
