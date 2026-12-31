import 'package:material_ui/material_ui.dart';
import 'package:mindbridge/core/theme/app_colors.dart';

/// Clean, minimalist brand identity widget for MindBridge.
///
/// Supports both light surfaces and dark navy hero backgrounds.
class MindBridgeLogo extends StatelessWidget {
  const MindBridgeLogo({
    super.key,
    this.badgeSize = 56,
    this.fontSize = 26,
    this.axis = Axis.vertical,
    this.showSubtitle = false,
    this.onDarkBackground = false,
  });

  final double badgeSize;
  final double fontSize;
  final Axis axis;
  final bool showSubtitle;
  final bool onDarkBackground;

  @override
  Widget build(BuildContext context) {
    final Color primaryWordColor =
        onDarkBackground ? AppColors.white : AppColors.deepNavy;
    final Color secondaryWordColor =
        onDarkBackground ? const Color(0xFF8BE0DA) : AppColors.teal;
    final Color subtitleColor = onDarkBackground
        ? AppColors.white.withValues(alpha: 0.72)
        : AppColors.textMuted;

    final Widget emblem = Container(
      width: badgeSize,
      height: badgeSize,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(badgeSize * 0.34),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.softPurple,
            AppColors.teal,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: (onDarkBackground ? AppColors.tealSoft : AppColors.softPurple)
                .withValues(alpha: 0.28),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: EdgeInsets.all(badgeSize * 0.22),
      child: CustomPaint(
        painter: _BridgeEmblemPainter(),
      ),
    );

    final Widget wordmark = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: 'Mind',
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w800,
                  color: primaryWordColor,
                  letterSpacing: -0.6,
                ),
              ),
              TextSpan(
                text: 'Bridge',
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w800,
                  color: secondaryWordColor,
                  letterSpacing: -0.6,
                ),
              ),
            ],
          ),
        ),
        if (showSubtitle) ...[
          const SizedBox(height: 5),
          Text(
            'MENTAL WELLNESS',
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: subtitleColor,
              letterSpacing: 2.3,
            ),
          ),
        ],
      ],
    );

    if (axis == Axis.horizontal) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          emblem,
          const SizedBox(width: 12),
          wordmark,
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        emblem,
        const SizedBox(height: 14),
        wordmark,
      ],
    );
  }
}

class _BridgeEmblemPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    final Paint strokePaint = Paint()
      ..color = AppColors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.115
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(
      Offset(w * 0.5, h * 0.22),
      w * 0.105,
      Paint()..color = AppColors.white,
    );

    final Path archPath = Path()
      ..moveTo(w * 0.08, h * 0.72)
      ..quadraticBezierTo(w * 0.5, h * 0.26, w * 0.92, h * 0.72);
    canvas.drawPath(archPath, strokePaint);

    final Paint waterPaint = Paint()
      ..color = AppColors.white.withValues(alpha: 0.78)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.085
      ..strokeCap = StrokeCap.round;

    final Path waterPath = Path()
      ..moveTo(w * 0.14, h * 0.87)
      ..quadraticBezierTo(w * 0.35, h * 0.80, w * 0.5, h * 0.87)
      ..quadraticBezierTo(w * 0.65, h * 0.94, w * 0.86, h * 0.87);
    canvas.drawPath(waterPath, waterPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
