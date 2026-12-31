import 'package:material_ui/material_ui.dart';
import 'package:mindbridge/core/theme/app_colors.dart';
import 'package:mindbridge/core/widgets/selectable_option_chip.dart';
import 'package:mindbridge/features/profile/models/user_profile.dart';

/// Shared single-select option group used in Onboarding and Edit Profile.
class SingleChoiceGroup extends StatelessWidget {
  const SingleChoiceGroup({
    super.key,
    required this.title,
    required this.options,
    required this.selectedValue,
    required this.onSelected,
    this.subtitle,
    this.useTealAccent = false,
  });

  final String title;
  final String? subtitle;
  final List<String> options;
  final String selectedValue;
  final ValueChanged<String> onSelected;
  final bool useTealAccent;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle!,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ],
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: options.map((String option) {
            return SelectableOptionChip(
              label: option,
              selected: selectedValue == option,
              useTealAccent: useTealAccent,
              onTap: () => onSelected(option),
            );
          }).toList(),
        ),
      ],
    );
  }
}

/// Shared multi-select wellness goals selector (1 to 3 goals).
class WellnessGoalsGroup extends StatelessWidget {
  const WellnessGoalsGroup({
    super.key,
    required this.selectedGoals,
    required this.onToggleGoal,
    this.title = 'Select up to 3 wellness goals',
  });

  final List<String> selectedGoals;
  final ValueChanged<String> onToggleGoal;
  final String title;

  static const Map<String, IconData> _goalIcons = {
    'Manage Stress': Icons.spa_outlined,
    'Track Daily Moods': Icons.mood_rounded,
    'Reduce Anxiety': Icons.air_rounded,
    'Improve Sleep': Icons.bedtime_outlined,
    'Build Mindfulness': Icons.self_improvement_rounded,
    'Journal Consistently': Icons.edit_note_rounded,
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${selectedGoals.length}/3 selected',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.teal,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: ProfileOptions.wellnessGoals.map((String goal) {
            return SelectableOptionChip(
              label: goal,
              icon: _goalIcons[goal],
              selected: selectedGoals.contains(goal),
              onTap: () => onToggleGoal(goal),
            );
          }).toList(),
        ),
      ],
    );
  }
}
