import 'package:material_ui/material_ui.dart';
import 'package:mindbridge/core/theme/app_colors.dart';

/// Teal-mist mood intensity slider band (1 to 10 scale).
class MoodIntensitySlider extends StatelessWidget {
  const MoodIntensitySlider({
    super.key,
    required this.intensity,
    required this.onChanged,
  });

  final int intensity;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.tealLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Intensity',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onTealMist,
                ),
              ),
              Text(
                '$intensity / 10',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.teal,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppColors.deepPurple,
              inactiveTrackColor: AppColors.white,
              thumbColor: AppColors.deepPurple,
              overlayColor: AppColors.deepPurple.withValues(alpha: 0.14),
              trackHeight: 7,
              tickMarkShape: SliderTickMarkShape.noTickMark,
            ),
            child: Slider(
              value: intensity.toDouble(),
              min: 1,
              max: 10,
              divisions: 9,
              onChanged: (double value) => onChanged(value.round()),
            ),
          ),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Subtle',
                style: TextStyle(fontSize: 12, color: AppColors.onTealMist),
              ),
              Text(
                'Moderate',
                style: TextStyle(fontSize: 12, color: AppColors.onTealMist),
              ),
              Text(
                'Strong',
                style: TextStyle(fontSize: 12, color: AppColors.onTealMist),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
