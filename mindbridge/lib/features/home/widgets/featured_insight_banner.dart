import 'package:material_ui/material_ui.dart';
import 'package:mindbridge/core/theme/app_colors.dart';

/// High-contrast deep navy editorial insight banner for the Home Dashboard.
class FeaturedInsightBanner extends StatelessWidget {
  const FeaturedInsightBanner({
    super.key,
    required this.primaryGoal,
    required this.onReflectTap,
  });

  final String primaryGoal;
  final VoidCallback onReflectTap;

  String get _insightCopy {
    switch (primaryGoal) {
      case 'Improve Sleep':
        return 'Dimming screens 20 minutes before bed helps signal your brain to unwind gently.';
      case 'Reduce Anxiety':
        return 'Naming one worry on paper reduces mental clutter and restores present-moment focus.';
      case 'Build Mindfulness':
        return 'Three slow breaths before opening your laptop can shift the tone of your whole study block.';
      default:
        return 'Short, intentional pauses between tasks help prevent emotional burnout during busy weeks.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1A2036),
            AppColors.deepNavy,
            Color(0xFF282B54),
          ],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: AppColors.lavender.withValues(alpha: 0.16),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepNavy.withValues(alpha: 0.24),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            // Subtle ambient lavender glow inside the dark surface
            Positioned(
              top: -42,
              right: -32,
              child: IgnorePointer(
                child: Container(
                  width: 165,
                  height: 165,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.softPurple.withValues(alpha: 0.52),
                        AppColors.deepNavy.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Subtle teal ambient glow at bottom-left
            Positioned(
              bottom: -55,
              left: -35,
              child: IgnorePointer(
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.teal.withValues(alpha: 0.32),
                        AppColors.deepNavy.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.teal.withValues(alpha: 0.26),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFF8BE0DA)
                                .withValues(alpha: 0.24),
                          ),
                        ),
                        child: const Text(
                          'FEATURED INSIGHT',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF8BE0DA),
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.white.withValues(alpha: 0.09),
                        ),
                        child: const Icon(
                          Icons.auto_awesome_rounded,
                          size: 16,
                          color: AppColors.lavender,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _insightCopy,
                    style: const TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w500,
                      color: AppColors.white,
                      height: 1.48,
                    ),
                  ),
                  const SizedBox(height: 18),
                  InkWell(
                    onTap: onReflectTap,
                    borderRadius: BorderRadius.circular(22),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: AppColors.white.withValues(alpha: 0.16),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Reflect with AI Companion',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.white,
                            ),
                          ),
                          SizedBox(width: 7),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 15,
                            color: AppColors.lavender,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
