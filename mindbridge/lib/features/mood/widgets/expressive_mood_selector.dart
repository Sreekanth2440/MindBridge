import 'package:material_ui/material_ui.dart';
import 'package:mindbridge/core/theme/app_colors.dart';
import 'package:mindbridge/features/mood/models/mood_entry.dart';
import 'package:mindbridge/features/mood/widgets/mood_face_orb.dart';

/// Expressive mood illustration orb paired with a 5-emotion horizontal selector.
class ExpressiveMoodSelector extends StatelessWidget {
  const ExpressiveMoodSelector({
    super.key,
    required this.selectedPreset,
    required this.onSelect,
  });

  final MoodPreset selectedPreset;
  final ValueChanged<MoodPreset> onSelect;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        MoodFaceOrb(
          expression: selectedPreset.expression,
          size: 112,
        ),
        const SizedBox(height: 16),

        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Column(
            key: ValueKey<String>(selectedPreset.label),
            children: [
              Text(
                selectedPreset.label,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.deepNavy,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                selectedPreset.description,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // 5-emotion horizontal grid matching the HTML design
        Row(
          children: MoodPreset.all.asMap().entries.map((
            MapEntry<int, MoodPreset> item,
          ) {
            final int index = item.key;
            final MoodPreset preset = item.value;
            final bool isSelected = preset.label == selectedPreset.label;

            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: index < MoodPreset.all.length - 1 ? 8 : 0,
                ),
                child: Material(
                  color: isSelected ? AppColors.deepPurple : AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    onTap: () => onSelect(preset),
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 4,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            preset.icon,
                            size: 20,
                            color: isSelected
                                ? AppColors.white
                                : AppColors.deepNavy,
                          ),
                          const SizedBox(height: 5),
                          Text(
                            preset.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: isSelected
                                  ? AppColors.white
                                  : AppColors.deepNavy,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
