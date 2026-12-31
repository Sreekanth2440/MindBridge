import 'package:material_ui/material_ui.dart';
import 'package:mindbridge/core/theme/app_colors.dart';
import 'package:mindbridge/features/insights/models/analytics_summary.dart';

/// Custom-painted smooth cubic Bezier mood trend line and gradient area chart.
class MoodTrendChart extends StatefulWidget {
  const MoodTrendChart({
    super.key,
    required this.points,
    required this.title,
  });

  final List<TrendPoint> points;
  final String title;

  @override
  State<MoodTrendChart> createState() => _MoodTrendChartState();
}

class _MoodTrendChartState extends State<MoodTrendChart> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.points.isNotEmpty ? widget.points.length - 1 : 0;
  }

  @override
  void didUpdateWidget(covariant MoodTrendChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.points.length != oldWidget.points.length) {
      _selectedIndex = widget.points.isNotEmpty ? widget.points.length - 1 : 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final TrendPoint? activePoint = widget.points.isNotEmpty
        ? widget.points[_selectedIndex.clamp(0, widget.points.length - 1)]
        : null;

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderSoft.withValues(alpha: 0.75)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Text(
                widget.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.deepNavy,
                ),
              ),
              if (activePoint != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.tealLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${activePoint.label} • ${activePoint.moodLabel} '
                    '(${activePoint.score.toStringAsFixed(1)})',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onTealMist,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 150,
            child: CustomPaint(
              painter: _TrendLinePainter(
                points: widget.points,
                selectedIndex: _selectedIndex,
              ),
              child: const SizedBox.expand(),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: List<Widget>.generate(widget.points.length, (int index) {
              final TrendPoint point = widget.points[index];
              final bool isSelected = index == _selectedIndex;

              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _selectedIndex = index),
                  behavior: HitTestBehavior.opaque,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.lavenderLight
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      point.label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected
                            ? AppColors.deepPurple
                            : AppColors.textSecondary,
                      ),
                    ),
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

class _TrendLinePainter extends CustomPainter {
  _TrendLinePainter({
    required this.points,
    required this.selectedIndex,
  });

  final List<TrendPoint> points;
  final int selectedIndex;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    const double topPad = 14;
    const double bottomPad = 14;
    const double sidePad = 14;
    final double usableWidth = size.width - (sidePad * 2);
    final double usableHeight = size.height - topPad - bottomPad;

    // Subtle warm-cream reference grid lines
    final Paint gridPaint = Paint()
      ..color = AppColors.borderSoft.withValues(alpha: 0.6)
      ..strokeWidth = 1;

    for (int i = 0; i <= 2; i++) {
      final double y = topPad + (usableHeight * (i / 2));
      canvas.drawLine(
        Offset(sidePad, y),
        Offset(size.width - sidePad, y),
        gridPaint,
      );
    }

    final List<Offset> offsets = List<Offset>.generate(points.length, (int i) {
      final double dx = points.length == 1
          ? size.width / 2
          : sidePad + (usableWidth * (i / (points.length - 1)));
      final double normalized = ((points[i].score - 1.0) / 4.0).clamp(0.0, 1.0);
      final double dy = topPad + usableHeight * (1 - normalized);
      return Offset(dx, dy);
    });

    final Path linePath = Path()..moveTo(offsets.first.dx, offsets.first.dy);
    for (int i = 0; i < offsets.length - 1; i++) {
      final Offset p0 = offsets[i];
      final Offset p1 = offsets[i + 1];
      final double midX = (p0.dx + p1.dx) / 2;
      linePath.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
    }

    // Soft teal-to-lavender gradient fill beneath curve
    final Path fillPath = Path.from(linePath)
      ..lineTo(offsets.last.dx, size.height)
      ..lineTo(offsets.first.dx, size.height)
      ..close();

    final Paint fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.teal.withValues(alpha: 0.18),
          AppColors.lavenderLight.withValues(alpha: 0.04),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(fillPath, fillPaint);

    // Smooth purple-to-teal curve stroke
    final Paint strokePaint = Paint()
      ..shader = const LinearGradient(
        colors: [
          AppColors.deepPurple,
          AppColors.teal,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(linePath, strokePaint);

    // Data point nodes
    for (int i = 0; i < offsets.length; i++) {
      final bool isSelected = i == selectedIndex;
      if (isSelected) {
        canvas.drawCircle(
          offsets[i],
          10,
          Paint()..color = AppColors.lavenderLight,
        );
      }
      canvas.drawCircle(
        offsets[i],
        isSelected ? 5.5 : 3.8,
        Paint()
          ..color = isSelected ? AppColors.deepPurple : AppColors.teal,
      );
      if (isSelected) {
        canvas.drawCircle(
          offsets[i],
          2.2,
          Paint()..color = AppColors.white,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TrendLinePainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.selectedIndex != selectedIndex;
  }
}
