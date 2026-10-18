import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class MedicationFrequencyChartSection extends StatefulWidget {
  const MedicationFrequencyChartSection({super.key});

  @override
  State<MedicationFrequencyChartSection> createState() =>
      _MedicationFrequencyChartSectionState();
}

class _MedicationFrequencyChartSectionState
    extends State<MedicationFrequencyChartSection> {
  bool _isWeekly = true; // true: Tuần này, false: Tháng này

  final List<double> _weekData = [1.0, 1.0, 0.8, 1.0, 1.0, 0.9, 1.0];
  final List<String> _weekLabels = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];

  final List<double> _monthData = [0.92, 0.96, 0.90, 0.98];
  final List<String> _monthLabels = ['Tuần 1', 'Tuần 2', 'Tuần 3', 'Tuần 4'];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final data = _isWeekly ? _weekData : _monthData;
    final labels = _isWeekly ? _weekLabels : _monthLabels;
    final avgCompliance = (data.reduce((a, b) => a + b) / data.length * 100).round();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header Row: Tiêu đề + Toggle Tuần/Tháng (Responsive zero-overflow)
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.show_chart_rounded,
                        size: 16,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Tần suất uống thuốc',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Segmented Toggle
              Container(
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                padding: const EdgeInsets.all(2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildToggleBtn('Tuần', _isWeekly, () {
                      if (!_isWeekly) setState(() => _isWeekly = true);
                    }),
                    _buildToggleBtn('Tháng', !_isWeekly, () {
                      if (_isWeekly) setState(() => _isWeekly = false);
                    }),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Compliance metric mini row
          Row(
            children: [
              Text(
                '$avgCompliance%',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_circle_rounded, size: 12, color: AppColors.success),
                      SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          'Tuân thủ đều đặn',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: AppColors.success,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _isWeekly ? '7 ngày qua' : 'Tháng này',
                style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Custom Line Chart
          SizedBox(
            height: 54,
            width: double.infinity,
            child: CustomPaint(
              painter: _SmoothLineChartPainter(
                data: data,
                labels: labels,
                lineColor: AppColors.primary,
                gradientColor: AppColors.primary.withValues(alpha: 0.25),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleBtn(String label, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _SmoothLineChartPainter extends CustomPainter {
  final List<double> data;
  final List<String> labels;
  final Color lineColor;
  final Color gradientColor;

  _SmoothLineChartPainter({
    required this.data,
    required this.labels,
    required this.lineColor,
    required this.gradientColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final bottomPadding = 18.0;
    final chartHeight = size.height - bottomPadding;
    final width = size.width;
    final stepX = width / (data.length - 1);

    final points = <Offset>[];
    for (int i = 0; i < data.length; i++) {
      final x = i * stepX;
      // data ranges 0.0 to 1.0, map to top 6 to chartHeight
      final y = chartHeight - (data[i] * (chartHeight - 8));
      points.add(Offset(x, y));
    }

    // Path for line
    final path = Path();
    path.moveTo(points[0].dx, points[0].dy);

    for (int i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final controlX = (p0.dx + p1.dx) / 2;
      path.cubicTo(controlX, p0.dy, controlX, p1.dy, p1.dx, p1.dy);
    }

    // Gradient fill below the line
    final fillPath = Path.from(path)
      ..lineTo(points.last.dx, chartHeight)
      ..lineTo(points.first.dx, chartHeight)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          gradientColor,
          gradientColor.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, width, chartHeight));

    canvas.drawPath(fillPath, fillPaint);

    // Line Paint
    final strokePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, strokePaint);

    // Points & Labels
    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    );

    for (int i = 0; i < points.length; i++) {
      // Glow dot for points
      final dotPaint = Paint()..color = Colors.white;
      final borderDotPaint = Paint()
        ..color = lineColor
        ..strokeWidth = 2.0
        ..style = PaintingStyle.stroke;

      canvas.drawCircle(points[i], 3.5, dotPaint);
      canvas.drawCircle(points[i], 3.5, borderDotPaint);

      // Label
      textPainter.text = TextSpan(
        text: labels[i],
        style: const TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(points[i].dx - textPainter.width / 2, chartHeight + 4),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SmoothLineChartPainter oldDelegate) {
    return oldDelegate.data != data || oldDelegate.isWeekly != (labels.length == 7);
  }

  bool get isWeekly => labels.length == 7;
}
