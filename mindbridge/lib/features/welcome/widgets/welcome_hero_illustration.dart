import 'package:material_ui/material_ui.dart';
import 'package:mindbridge/core/theme/app_colors.dart';
import 'package:mindbridge/core/widgets/mindbridge_logo.dart';

/// Atmospheric hero centerpiece with subtle breathing rings over a deep navy sky.
class WelcomeHeroSection extends StatefulWidget {
  const WelcomeHeroSection({
    super.key,
    this.isCompact = false,
  });

  final bool isCompact;

  @override
  State<WelcomeHeroSection> createState() => _WelcomeHeroSectionState();
}

class _WelcomeHeroSectionState extends State<WelcomeHeroSection>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breathController;
  late final Animation<double> _breathAnimation;

  @override
  void initState() {
    super.initState();
    _breathController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4400),
    )..repeat(reverse: true);

    _breathAnimation = CurvedAnimation(
      parent: _breathController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _breathController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double haloBase = widget.isCompact ? 134 : 168;

    return SizedBox(
      width: double.infinity,
      height: widget.isCompact ? 196 : 248,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Subtle luminous breathing aura rings
          AnimatedBuilder(
            animation: _breathAnimation,
            builder: (BuildContext context, Widget? child) {
              final double pulse = _breathAnimation.value;
              final double outerSize = haloBase + (pulse * 22);
              final double innerSize = (haloBase * 0.72) + (pulse * 12);

              return Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: outerSize,
                    height: outerSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.softPurple.withValues(alpha: 0.14),
                      border: Border.all(
                        color: AppColors.lavender.withValues(alpha: 0.16),
                      ),
                    ),
                  ),
                  Container(
                    width: innerSize,
                    height: innerSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.tealSoft.withValues(alpha: 0.12),
                      border: Border.all(
                        color: AppColors.tealSoft.withValues(alpha: 0.2),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),

          // Minimal MindBridge brand identity on dark navy sky
          MindBridgeLogo(
            badgeSize: widget.isCompact ? 54 : 64,
            fontSize: widget.isCompact ? 24 : 28,
            axis: Axis.vertical,
            showSubtitle: true,
            onDarkBackground: true,
          ),
        ],
      ),
    );
  }
}
