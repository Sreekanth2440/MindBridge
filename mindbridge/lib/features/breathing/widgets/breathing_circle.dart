import 'package:material_ui/material_ui.dart';
import 'package:mindbridge/core/theme/app_colors.dart';
import 'package:mindbridge/features/breathing/models/breathing_pattern.dart';

/// Large animated concentric breathing circle for guided relaxation.
class BreathingCircle extends StatelessWidget {
  const BreathingCircle({
    super.key,
    required this.phaseState,
    required this.isRunning,
    required this.isCompleted,
    this.maxDiameter = 260,
  });

  final BreathingPhaseState phaseState;
  final bool isRunning;
  final bool isCompleted;
  final double maxDiameter;

  @override
  Widget build(BuildContext context) {
    final double scale = isCompleted
        ? 0.84
        : isRunning
            ? phaseState.targetScale
            : 0.74;

    final Duration animDuration = isRunning
        ? Duration(
            milliseconds:
                (phaseState.phaseDurationSeconds * 1000).clamp(600, 8000),
          )
        : const Duration(milliseconds: 550);

    final Color ringAccent = phaseState.phase == BreathingPhase.exhale ||
            phaseState.phase == BreathingPhase.rest
        ? AppColors.lavender
        : const Color(0xFF8BE0DA);

    return SizedBox(
      width: maxDiameter,
      height: maxDiameter,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer ambient breathing ring
          AnimatedContainer(
            duration: animDuration,
            curve: Curves.easeInOut,
            width: maxDiameter * scale,
            height: maxDiameter * scale,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: ringAccent.withValues(alpha: 0.12),
              border: Border.all(
                color: ringAccent.withValues(alpha: 0.25),
                width: 1.5,
              ),
            ),
          ),

          // Middle translucent halo
          AnimatedContainer(
            duration: animDuration,
            curve: Curves.easeInOut,
            width: maxDiameter * scale * 0.78,
            height: maxDiameter * scale * 0.78,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: ringAccent.withValues(alpha: 0.18),
            ),
          ),

          // Core circle holding phase prompt & countdown
          AnimatedContainer(
            duration: animDuration,
            curve: Curves.easeInOut,
            width: (maxDiameter * scale * 0.62).clamp(94.0, maxDiameter),
            height: (maxDiameter * scale * 0.62).clamp(94.0, maxDiameter),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.teal.withValues(alpha: 0.85),
                  AppColors.softPurple.withValues(alpha: 0.85),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: ringAccent.withValues(alpha: 0.24),
                  blurRadius: 28,
                  spreadRadius: 2,
                ),
              ],
            ),
            alignment: Alignment.center,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    isCompleted ? 'Well Done' : phaseState.label,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.white,
                      letterSpacing: 0.3,
                    ),
                  ),
                  if (isRunning && !isCompleted) ...[
                    const SizedBox(height: 2),
                    Text(
                      '${phaseState.phaseSecondsLeft}',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.white.withValues(alpha: 0.92),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
