import 'package:material_ui/material_ui.dart';
import 'package:mindbridge/core/theme/app_colors.dart';
import 'package:mindbridge/core/widgets/mindbridge_button.dart';
import 'package:mindbridge/features/assessment/models/wellness_assessment.dart';
import 'package:mindbridge/features/assessment/services/mock_assessment_service.dart';
import 'package:mindbridge/features/breathing/screens/breathing_session_screen.dart';
import 'package:mindbridge/features/consultants/screens/consultants_screen.dart';
import 'package:mindbridge/features/support/screens/support_resources_screen.dart';

/// Guided stress & emotional wellness check-in with personalized recommendations.
class AssessmentScreen extends StatefulWidget {
  const AssessmentScreen({
    super.key,
    required this.userId,
    this.onNavigateTab,
  });

  final String userId;
  final ValueChanged<int>? onNavigateTab;

  @override
  State<AssessmentScreen> createState() => _AssessmentScreenState();
}

class _AssessmentScreenState extends State<AssessmentScreen> {
  final List<int?> _answers = List<int?>.filled(
    AssessmentQuestion.questions.length,
    null,
  );
  int _currentIndex = 0;
  bool _isSubmitting = false;
  AssessmentResult? _result;

  Future<void> _selectAnswer(int score) async {
    setState(() => _answers[_currentIndex] = score);

    if (_currentIndex < AssessmentQuestion.questions.length - 1) {
      await Future<void>.delayed(const Duration(milliseconds: 160));
      if (!mounted) return;
      setState(() => _currentIndex += 1);
    }
  }

  Future<void> _submit() async {
    if (_answers.any((int? item) => item == null)) return;

    setState(() => _isSubmitting = true);
    final AssessmentResult result = await MockAssessmentService.instance
        .submitAssessment(
      userId: widget.userId,
      scores: _answers.map((int? e) => e!).toList(),
    );

    if (!mounted) return;
    setState(() {
      _isSubmitting = false;
      _result = result;
    });
  }

  void _handleRecommendationAction(RecommendationAction action) {
    switch (action) {
      case RecommendationAction.breathing:
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const BreathingSessionScreen(),
          ),
        );
      case RecommendationAction.support:
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const SupportResourcesScreen(),
          ),
        );
      case RecommendationAction.consultants:
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ConsultantsScreen(userId: widget.userId),
          ),
        );
      case RecommendationAction.journal:
        Navigator.of(context).pop();
        widget.onNavigateTab?.call(1);
      case RecommendationAction.companion:
        Navigator.of(context).pop();
        widget.onNavigateTab?.call(2);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_result != null) {
      return _AssessmentResultView(
        result: _result!,
        onActionTap: _handleRecommendationAction,
        onRetake: () {
          setState(() {
            for (int i = 0; i < _answers.length; i++) {
              _answers[i] = null;
            }
            _currentIndex = 0;
            _result = null;
          });
        },
      );
    }

    final AssessmentQuestion question =
        AssessmentQuestion.questions[_currentIndex];
    final int? selectedScore = _answers[_currentIndex];
    final bool isLast =
        _currentIndex == AssessmentQuestion.questions.length - 1;
    final double progress =
        (_currentIndex + 1) / AssessmentQuestion.questions.length;

    return Scaffold(
      backgroundColor: AppColors.lavenderMist,
      appBar: AppBar(
        backgroundColor: AppColors.lavenderMist,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          tooltip: 'Close',
          icon: const Icon(
            Icons.close_rounded,
            color: AppColors.deepNavy,
          ),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: const Text(
          'Wellness Check-in',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.deepNavy,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 8, 22, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            question.category.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.teal,
                              letterSpacing: 1.3,
                            ),
                          ),
                          Text(
                            '${_currentIndex + 1} / ${AssessmentQuestion.questions.length}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.deepPurple,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 7,
                          backgroundColor: AppColors.lavenderSoft,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.deepPurple,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(22, 24, 22, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          question.prompt,
                          style: const TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                            color: AppColors.deepNavy,
                            height: 1.28,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Think about your experience over the last few days.',
                          style: TextStyle(
                            fontSize: 13.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 24),
                        ...List<Widget>.generate(
                          AssessmentQuestion.frequencyLabels.length,
                          (int score) {
                            final bool selected = selectedScore == score;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Material(
                                color: selected
                                    ? AppColors.deepPurple
                                    : AppColors.white,
                                borderRadius: BorderRadius.circular(18),
                                child: InkWell(
                                  onTap: () => _selectAnswer(score),
                                  borderRadius: BorderRadius.circular(18),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 18,
                                      vertical: 16,
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            AssessmentQuestion
                                                .frequencyLabels[score],
                                            style: TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w600,
                                              color: selected
                                                  ? AppColors.white
                                                  : AppColors.deepNavy,
                                            ),
                                          ),
                                        ),
                                        Icon(
                                          selected
                                              ? Icons.check_circle_rounded
                                              : Icons.circle_outlined,
                                          size: 20,
                                          color: selected
                                              ? AppColors.white
                                              : AppColors.textMuted,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 8, 22, 20),
                  child: Row(
                    children: [
                      if (_currentIndex > 0) ...[
                        OutlinedButton(
                          onPressed: _isSubmitting
                              ? null
                              : () => setState(() => _currentIndex -= 1),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(88, 54),
                          ),
                          child: const Text('Back'),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: MindBridgeButton(
                          label: isLast ? 'See Insights' : 'Next',
                          primaryColor: AppColors.deepNavy,
                          isLoading: _isSubmitting,
                          onPressed: selectedScore == null
                              ? null
                              : isLast
                                  ? _submit
                                  : () => setState(() => _currentIndex += 1),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AssessmentResultView extends StatelessWidget {
  const _AssessmentResultView({
    required this.result,
    required this.onActionTap,
    required this.onRetake,
  });

  final AssessmentResult result;
  final ValueChanged<RecommendationAction> onActionTap;
  final VoidCallback onRetake;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmCream,
      appBar: AppBar(
        backgroundColor: AppColors.warmCream,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          tooltip: 'Done',
          icon: const Icon(Icons.close_rounded, color: AppColors.deepNavy),
          onPressed: () => Navigator.of(context).pop(result),
        ),
        title: const Text(
          'Your Wellness Summary',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.deepNavy,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 10, 22, 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: AppColors.deepNavy,
                      borderRadius: BorderRadius.circular(26),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CHECK-IN SCORE • ${result.totalScore} / ${result.maxScore}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF8BE0DA),
                            letterSpacing: 1.3,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          result.levelTitle,
                          style: const TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                            color: AppColors.white,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          result.summary,
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.white.withValues(alpha: 0.84),
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  const Text(
                    'RECOMMENDED FOR YOU',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textMuted,
                      letterSpacing: 1.3,
                    ),
                  ),
                  const SizedBox(height: 10),

                  ...result.recommendations.map((WellnessRecommendation rec) {
                    return Column(
                      children: [
                        const Divider(height: 1, color: AppColors.borderSoft),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      rec.title,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.deepNavy,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      rec.subtitle,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: AppColors.textSecondary,
                                        height: 1.4,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              TextButton(
                                onPressed: () => onActionTap(rec.action),
                                style: TextButton.styleFrom(
                                  backgroundColor: AppColors.lavenderLight,
                                  foregroundColor: AppColors.deepPurple,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                ),
                                child: Text(
                                  rec.actionLabel,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  }),
                  const Divider(height: 1, color: AppColors.borderSoft),
                  const SizedBox(height: 22),

                  MindBridgeButton(
                    label: 'Done',
                    primaryColor: AppColors.deepNavy,
                    onPressed: () => Navigator.of(context).pop(result),
                  ),
                  const SizedBox(height: 10),
                  MindBridgeButton(
                    label: 'Retake Check-in',
                    variant: MindBridgeButtonVariant.secondary,
                    secondaryColor: AppColors.white,
                    onPressed: onRetake,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'This self-check supports everyday reflection and is not a '
                    'clinical diagnosis or medical screening.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
