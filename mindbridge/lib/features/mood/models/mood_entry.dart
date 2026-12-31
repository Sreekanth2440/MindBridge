import 'package:material_ui/material_ui.dart';
import 'package:mindbridge/core/theme/app_colors.dart';

/// Supported mood presets matching MindBridge's custom expressive UI.
enum MoodExpression { serene, hopeful, reflective, heavy, restless }

/// Expressive emotion preset with icon, subtitle, and palette colors.
class MoodPreset {
  const MoodPreset({
    required this.label,
    required this.description,
    required this.icon,
    required this.expression,
    required this.accentColor,
    required this.backdropColor,
  });

  final String label;
  final String description;
  final IconData icon;
  final MoodExpression expression;
  final Color accentColor;
  final Color backdropColor;

  static const List<MoodPreset> all = [
    MoodPreset(
      label: 'Serene',
      description: 'Steady, quiet, and grounded',
      icon: Icons.spa_rounded,
      expression: MoodExpression.serene,
      accentColor: AppColors.teal,
      backdropColor: AppColors.tealLight,
    ),
    MoodPreset(
      label: 'Hopeful',
      description: 'Lightness and forward energy',
      icon: Icons.wb_sunny_outlined,
      expression: MoodExpression.hopeful,
      accentColor: Color(0xFF3E7A6E),
      backdropColor: Color(0xFFE7F2EC),
    ),
    MoodPreset(
      label: 'Reflective',
      description: 'Thoughtful and inward-looking',
      icon: Icons.nights_stay_outlined,
      expression: MoodExpression.reflective,
      accentColor: AppColors.softPurple,
      backdropColor: AppColors.lavenderLight,
    ),
    MoodPreset(
      label: 'Heavy',
      description: 'Low energy or carrying weight',
      icon: Icons.cloud_outlined,
      expression: MoodExpression.heavy,
      accentColor: AppColors.deepPurple,
      backdropColor: Color(0xFFE4DDF4),
    ),
    MoodPreset(
      label: 'Restless',
      description: 'Mind racing or unsettled',
      icon: Icons.air_rounded,
      expression: MoodExpression.restless,
      accentColor: Color(0xFF7B578C),
      backdropColor: Color(0xFFF1E6F5),
    ),
  ];

  static MoodPreset byLabel(String label) {
    return all.firstWhere(
      (MoodPreset preset) => preset.label == label,
      orElse: () => all.first,
    );
  }
}

/// Represents a single daily mood check-in and optional journal entry.
///
/// Maps cleanly to the future Django REST `MoodEntry` serializer.
class MoodEntry {
  const MoodEntry({
    required this.id,
    required this.userId,
    required this.moodLabel,
    required this.intensity,
    required this.factors,
    required this.journalText,
    required this.createdAt,
    this.sentimentLabel,
    this.needsSupportGuidance = false,
  });

  final String id;
  final String userId;
  final String moodLabel;
  final int intensity; // 1 to 10 scale
  final List<String> factors;
  final String journalText;
  final DateTime createdAt;
  final String? sentimentLabel;
  final bool needsSupportGuidance;

  MoodPreset get preset => MoodPreset.byLabel(moodLabel);
}
