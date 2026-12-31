import 'package:material_ui/material_ui.dart';
import 'package:mindbridge/core/theme/app_colors.dart';
import 'package:mindbridge/features/mood/models/mood_entry.dart';

/// Custom-painted expressive mood face orb matching the Stitch vector design.
class MoodFaceOrb extends StatelessWidget {
  const MoodFaceOrb({
    super.key,
    required this.expression,
    this.size = 112,
  });

  final MoodExpression expression;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.lavenderLight,
      ),
      alignment: Alignment.center,
      child: CustomPaint(
        size: Size(size * 0.72, size * 0.72),
        painter: _MoodFacePainter(expression: expression),
      ),
    );
  }
}

class _MoodFacePainter extends CustomPainter {
  _MoodFacePainter({required this.expression});

  final MoodExpression expression;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    // Inner pure white face circle
    canvas.drawCircle(
      Offset(w * 0.5, h * 0.5),
      w * 0.46,
      Paint()..color = AppColors.white,
    );

    // Navy ink eyes
    final Paint eyePaint = Paint()..color = AppColors.deepNavy;
    final double eyeRadius = w * 0.04;
    canvas.drawCircle(Offset(w * 0.36, h * 0.42), eyeRadius, eyePaint);
    canvas.drawCircle(Offset(w * 0.64, h * 0.42), eyeRadius, eyePaint);

    // Expressive deep purple mouth path
    final Paint mouthPaint = Paint()
      ..color = AppColors.deepPurple
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.042
      ..strokeCap = StrokeCap.round;

    final Path mouth = Path();
    switch (expression) {
      case MoodExpression.serene:
        mouth
          ..moveTo(w * 0.37, h * 0.58)
          ..quadraticBezierTo(w * 0.50, h * 0.69, w * 0.63, h * 0.58);
      case MoodExpression.hopeful:
        mouth
          ..moveTo(w * 0.35, h * 0.56)
          ..quadraticBezierTo(w * 0.50, h * 0.71, w * 0.65, h * 0.56);
      case MoodExpression.reflective:
        mouth
          ..moveTo(w * 0.37, h * 0.60)
          ..lineTo(w * 0.63, h * 0.60);
      case MoodExpression.heavy:
        mouth
          ..moveTo(w * 0.37, h * 0.64)
          ..quadraticBezierTo(w * 0.50, h * 0.55, w * 0.63, h * 0.64);
      case MoodExpression.restless:
        mouth
          ..moveTo(w * 0.34, h * 0.61)
          ..quadraticBezierTo(w * 0.42, h * 0.57, w * 0.50, h * 0.61)
          ..quadraticBezierTo(w * 0.58, h * 0.65, w * 0.66, h * 0.61);
    }

    canvas.drawPath(mouth, mouthPaint);
  }

  @override
  bool shouldRepaint(covariant _MoodFacePainter oldDelegate) {
    return oldDelegate.expression != expression;
  }
}
