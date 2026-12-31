import 'package:mindbridge/features/assessment/models/wellness_assessment.dart';

/// Evaluates wellness check-in answers and stores the latest mock result.
///
/// Maps to future Django endpoints (`POST /api/assessments/`).
class MockAssessmentService {
  MockAssessmentService._();

  static final MockAssessmentService instance = MockAssessmentService._();

  final Map<String, AssessmentResult> _latestByUser = {};

  AssessmentResult? getLatestResult(String userId) => _latestByUser[userId];

  Future<AssessmentResult> submitAssessment({
    required String userId,
    required List<int> scores,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 450));

    final int total = scores.fold<int>(0, (int sum, int item) => sum + item);
    final int maxScore = AssessmentQuestion.questions.length * 3;

    late final String levelTitle;
    late final String summary;
    late final bool showSupportNotice;
    late final List<WellnessRecommendation> recommendations;

    if (total <= 4) {
      levelTitle = 'Steady & Balanced';
      summary =
          'Your recent responses suggest a calm, manageable stress baseline. '
          'Keep nurturing the habits that support your routine.';
      showSupportNotice = false;
      recommendations = const [
        WellnessRecommendation(
          title: 'Capture What’s Working',
          subtitle: 'Write a short gratitude or reflection note in your journal.',
          action: RecommendationAction.journal,
          actionLabel: 'Open Mood Journal',
        ),
        WellnessRecommendation(
          title: '2-Minute Mindful Reset',
          subtitle: 'Maintain clarity between study blocks with gentle breathing.',
          action: RecommendationAction.breathing,
          actionLabel: 'Start Breathing',
        ),
      ];
    } else if (total <= 9) {
      levelTitle = 'Mild Everyday Stress';
      summary =
          'You may be carrying a bit of study or routine pressure lately. '
          'Short intentional breaks can keep stress from building up.';
      showSupportNotice = false;
      recommendations = const [
        WellnessRecommendation(
          title: 'Box Calm Breathing',
          subtitle: 'Try 3 minutes of 4-4-4-4 pacing to reset your focus.',
          action: RecommendationAction.breathing,
          actionLabel: 'Start Breathing',
        ),
        WellnessRecommendation(
          title: 'Talk Through Priorities',
          subtitle: 'Check in with MindBridge Companion to unpack what feels heavy.',
          action: RecommendationAction.companion,
          actionLabel: 'Open AI Companion',
        ),
      ];
    } else if (total <= 13) {
      levelTitle = 'Elevated Stress Load';
      summary =
          'Things have felt demanding recently. Prioritize rest, smaller '
          'steps, and supportive conversations over pushing harder.';
      showSupportNotice = true;
      recommendations = const [
        WellnessRecommendation(
          title: '4-7-8 Relax Breathing',
          subtitle: 'Slow your nervous system down before sleep or study.',
          action: RecommendationAction.breathing,
          actionLabel: 'Breathe Now',
        ),
        WellnessRecommendation(
          title: 'Reflect with AI Companion',
          subtitle: 'Get gentle, structured support for exam or workload stress.',
          action: RecommendationAction.companion,
          actionLabel: 'Chat Now',
        ),
        WellnessRecommendation(
          title: 'Explore Support Resources',
          subtitle: 'View campus and 24/7 mental wellness helplines anytime.',
          action: RecommendationAction.support,
          actionLabel: 'View Helplines',
        ),
      ];
    } else {
      levelTitle = 'High Distress — Extra Care Recommended';
      summary =
          'You’ve been carrying a heavy emotional load lately. Please consider '
          'connecting with a trusted person, counselor, or support helpline.';
      showSupportNotice = true;
      recommendations = const [
        WellnessRecommendation(
          title: 'Explore Consultant Directory',
          subtitle: 'Browse qualified professionals across Kerala.',
          action: RecommendationAction.consultants,
          actionLabel: 'Browse Directory',
        ),
        WellnessRecommendation(
          title: 'Connect with Support & Helplines',
          subtitle:
              'Free, confidential 24/7 counselors are available whenever you need.',
          action: RecommendationAction.support,
          actionLabel: 'Open Helplines',
        ),
        WellnessRecommendation(
          title: 'Gentle Grounding & Breathing',
          subtitle: 'Take one calm minute right now to steady your breath.',
          action: RecommendationAction.breathing,
          actionLabel: 'Start Breathing',
        ),
        WellnessRecommendation(
          title: 'Talk in a Safe Space',
          subtitle: 'Share how you are feeling with MindBridge Companion.',
          action: RecommendationAction.companion,
          actionLabel: 'Open AI Companion',
        ),
      ];
    }

    final AssessmentResult result = AssessmentResult(
      totalScore: total,
      maxScore: maxScore,
      levelTitle: levelTitle,
      summary: summary,
      recommendations: recommendations,
      showSupportNotice: showSupportNotice,
      completedAt: DateTime.now(),
    );

    _latestByUser[userId] = result;
    return result;
  }
}
