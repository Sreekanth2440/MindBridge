/// Action targets for personalized wellness recommendations.
enum RecommendationAction { breathing, companion, journal, support, consultants }

/// Single question in the Student Stress & Emotional Wellness Check-in.
class AssessmentQuestion {
  const AssessmentQuestion({
    required this.id,
    required this.prompt,
    required this.category,
  });

  final String id;
  final String prompt;
  final String category;

  static const List<String> frequencyLabels = [
    'Not at all',
    'Several days',
    'More than half the days',
    'Nearly every day',
  ];

  static const List<AssessmentQuestion> questions = [
    AssessmentQuestion(
      id: 'q1',
      category: 'Academic Load',
      prompt:
          'How often have you felt overwhelmed by coursework, exams, or deadlines?',
    ),
    AssessmentQuestion(
      id: 'q2',
      category: 'Mental Rest',
      prompt: 'How often has it been difficult to quiet racing thoughts or unwind?',
    ),
    AssessmentQuestion(
      id: 'q3',
      category: 'Sleep Quality',
      prompt: 'How often have you struggled to fall asleep or wake up feeling rested?',
    ),
    AssessmentQuestion(
      id: 'q4',
      category: 'Daily Energy',
      prompt: 'How often have you felt emotionally drained or low on energy?',
    ),
    AssessmentQuestion(
      id: 'q5',
      category: 'Tension',
      prompt: 'How often have you felt restless, tense, or unusually on edge?',
    ),
    AssessmentQuestion(
      id: 'q6',
      category: 'Connection',
      prompt: 'How often have you felt isolated or hesitant to reach out for support?',
    ),
  ];
}

/// Personalized suggestion generated from an assessment result.
class WellnessRecommendation {
  const WellnessRecommendation({
    required this.title,
    required this.subtitle,
    required this.action,
    required this.actionLabel,
  });

  final String title;
  final String subtitle;
  final RecommendationAction action;
  final String actionLabel;
}

/// Evaluated summary of a completed wellness assessment.
class AssessmentResult {
  const AssessmentResult({
    required this.totalScore,
    required this.maxScore,
    required this.levelTitle,
    required this.summary,
    required this.recommendations,
    required this.showSupportNotice,
    required this.completedAt,
  });

  final int totalScore;
  final int maxScore;
  final String levelTitle;
  final String summary;
  final List<WellnessRecommendation> recommendations;
  final bool showSupportNotice;
  final DateTime completedAt;
}
