import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class StreakPetBadgeWidget extends StatelessWidget {
  final int streakDays;
  final bool hasMissedDoseToday;

  const StreakPetBadgeWidget({
    super.key,
    required this.streakDays,
    this.hasMissedDoseToday = false,
  });

  Map<String, dynamic> _getPetLevelInfo(int days) {
    if (days < 4) {
      return {
        'level': 1,
        'name': 'Bé Trứng Mầm',
        'icon': '🥚',
        'status': 'Đang ấp nở năng lượng',
        'nextMilestone': 4,
        'color': const Color(0xFFF59E0B),
      };
    } else if (days < 8) {
      return {
        'level': 2,
        'name': 'Bé Mầm Tinh Nghịch',
        'icon': '🌱',
        'status': 'Tràn đầy sức sống & vui vẻ',
        'nextMilestone': 8,
        'color': const Color(0xFF10B981),
      };
    } else if (days < 15) {
      return {
        'level': 3,
        'name': 'Rồng Mầm Dũng Mãnh',
        'icon': '🐉',
        'status': 'Chiến binh tuân thủ',
        'nextMilestone': 15,
        'color': const Color(0xFF3B82F6),
      };
    } else {
      return {
        'level': 4,
        'name': 'Linh Thú Huyền Thoại',
        'icon': '👑',
        'status': 'Vệ binh tối thượng',
        'nextMilestone': 30,
        'color': const Color(0xFF8B5CF6),
      };
    }
  }

  @override
  Widget build(BuildContext context) {
    final pet = _getPetLevelInfo(streakDays);
    final level = pet['level'] as int;
    final name = pet['name'] as String;
    final icon = hasMissedDoseToday ? '😴' : pet['icon'] as String;
    final color = pet['color'] as Color;
    final nextMilestone = pet['nextMilestone'] as int;
    final prevMilestone = level == 1
        ? 0
        : (level == 2 ? 4 : (level == 3 ? 8 : 15));
    final progress = level == 4
        ? 1.0
        : ((streakDays - prevMilestone) / (nextMilestone - prevMilestone))
              .clamp(0.0, 1.0);
    final daysToNext = level == 4 ? 0 : nextMilestone - streakDays;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: hasMissedDoseToday
              ? AppColors.warning.withValues(alpha: 0.4)
              : color.withValues(alpha: 0.25),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Pet Mascot Avatar with Level Glow
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      color.withValues(alpha: 0.2),
                      color.withValues(alpha: 0.05),
                    ],
                  ),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: color.withValues(alpha: 0.4),
                    width: 1.5,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(icon, style: const TextStyle(fontSize: 24)),
              ),
              Positioned(
                bottom: -2,
                right: -2,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white, width: 1.2),
                  ),
                  child: Text(
                    'Lv.$level',
                    style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(width: 14),

          // Pet Details & EXP Progress
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        hasMissedDoseToday ? '$name (Đang ngủ gật)' : name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13.5,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '$streakDays ngày 🔥',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: color,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 6),

                // EXP Progress Bar
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 5,
                    backgroundColor: AppColors.border.withAlpha(120),
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  ),
                ),

                const SizedBox(height: 5),

                // Level up hint or recovery hint
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        hasMissedDoseToday
                            ? 'Bắt đầu lại chuỗi ở ngày đủ cữ tiếp theo'
                            : (daysToNext > 0
                                  ? 'Còn $daysToNext ngày để lên Lv.${level + 1}'
                                  : 'Đã đạt cấp độ tối đa!'),
                        style: TextStyle(
                          fontSize: 10,
                          color: hasMissedDoseToday
                              ? const Color(0xFFB45309)
                              : AppColors.textSecondary,
                          fontWeight: hasMissedDoseToday
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${(progress * 100).toInt()}% EXP',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
